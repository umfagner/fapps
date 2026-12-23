import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../data/platform/platform_bridge.dart';
import '../../data/repositories/manifest_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/download_service.dart';
import '../../domain/models/device_platform.dart';
import '../../domain/models/download_task.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import '../../domain/services/version_comparator.dart';

enum HubSection {
  home,
  apps,
  updates,
  settings,
}

enum InstallRequestOutcome {
  started,
  needsDowngradeConfirm,
  needsInstallPermission,
  failed,
}

class PendingInstallAction {
  const PendingInstallAction({
    required this.app,
    required this.version,
    this.waitingForUninstall = false,
    this.waitingForPermission = false,
    this.cachedFilePath,
  });

  final ManagedApp app;
  final AppVersion version;
  final bool waitingForUninstall;
  final bool waitingForPermission;
  final String? cachedFilePath;
}

class HubController extends ChangeNotifier {
  HubController({
    required this._platformBridge,
    required this._settingsRepository,
    required this._manifestRepository,
    required this._downloadService,
    this._overridePlatform,
    this._overrideSelfVersion,
    this._overrideSelfVersionCode,
  });

  final PlatformBridge _platformBridge;
  final SettingsRepository _settingsRepository;
  final ManifestRepository _manifestRepository;
  final DownloadService _downloadService;
  final DevicePlatform? _overridePlatform;
  final String? _overrideSelfVersion;
  final int? _overrideSelfVersionCode;

  bool _initialized = false;
  bool _isSyncing = false;
  bool _isUpdatingAll = false;
  bool _silentInstallWindows = true;
  bool _useDemoManifest = true;
  String _manifestUrl = AppConstants.defaultManifestUrl;
  DateTime? _lastSync;
  ManifestSource _manifestSource = ManifestSource.demo;
  String? _statusMessage;
  String? _warningMessage;

  DeviceDiagnostics _device = const DeviceDiagnostics(
    platform: DevicePlatform.other,
    osVersion: '',
    deviceName: '',
  );

  String _selfVersion = '1.0.0';
  int _selfVersionCode = 100;
  int _cacheSizeBytes = 0;

  AppManifest? _manifest;
  final Map<String, InstalledAppInfo> _installedByAppId = {};
  final Map<String, DownloadTaskState> _downloadsByAppId = {};

  HubSection _selectedSection = HubSection.home;
  String? _selectedAppId;
  PendingInstallAction? _pendingInstall;

  // Getters
  bool get initialized => _initialized;
  bool get isSyncing => _isSyncing;
  bool get isUpdatingAll => _isUpdatingAll;
  bool get silentInstallWindows => _silentInstallWindows;
  bool get useDemoManifest => _useDemoManifest;
  String get manifestUrl => _manifestUrl;
  DateTime? get lastSync => _lastSync;
  ManifestSource get manifestSource => _manifestSource;
  String? get statusMessage => _statusMessage;
  String? get warningMessage => _warningMessage;
  DeviceDiagnostics get device => _device;
  DevicePlatform get platform => _device.platform;
  String get selfVersion => _selfVersion;
  int get selfVersionCode => _selfVersionCode;
  int get cacheSizeBytes => _cacheSizeBytes;
  AppManifest? get manifest => _manifest;
  HubSection get selectedSection => _selectedSection;
  String? get selectedAppId => _selectedAppId;
  PendingInstallAction? get pendingInstall => _pendingInstall;

  ManagedApp? get selfApp => _manifest?.selfApp;

  InstalledAppInfo get selfInstalledInfo => InstalledAppInfo(
        isInstalled: true,
        versionName: _selfVersion,
        versionCode: _selfVersionCode,
        detectionSource: 'Pacote atual',
      );

  AppVersion? get latestSelfVersion => selfApp?.latestVersionForPlatform(platform);

  bool get selfUpdateAvailable {
    final latest = latestSelfVersion;
    if (latest == null) return false;
    return resolveInstallStatus(
          installed: selfInstalledInfo,
          latestVersion: latest,
        ) ==
        AppInstallStatus.updateAvailable;
  }

  List<ManagedApp> get filteredApps {
    final m = _manifest;
    if (m == null) return const [];
    return m.appsForPlatform(platform, includeSelf: false);
  }

  ManagedApp? get selectedApp {
    final id = _selectedAppId;
    if (id == null) return null;
    for (final app in filteredApps) {
      if (app.id == id) return app;
    }
    return null;
  }

  InstalledAppInfo installedInfoFor(ManagedApp app) {
    if (app.isSelf || app.id == _manifest?.selfAppId) {
      return selfInstalledInfo;
    }
    return _installedByAppId[app.id] ?? InstalledAppInfo.notInstalled;
  }

  AppInstallStatus statusFor(ManagedApp app) {
    final latest = app.latestVersionForPlatform(platform);
    return resolveInstallStatus(
      installed: installedInfoFor(app),
      latestVersion: latest,
    );
  }

  DownloadTaskState? downloadFor(String appId) => _downloadsByAppId[appId];

  List<ManagedApp> get appsWithUpdates {
    return filteredApps
        .where((app) => statusFor(app) == AppInstallStatus.updateAvailable)
        .toList(growable: false);
  }

  int get totalPendingUpdates => appsWithUpdates.length + (selfUpdateAvailable ? 1 : 0);

  List<({ManagedApp app, AppVersion version})> get recentUpdates {
    final entries = <({ManagedApp app, AppVersion version})>[];
    for (final app in filteredApps) {
      final versions = app.versionsForPlatform(platform);
      if (versions.isNotEmpty) {
        entries.add((app: app, version: versions.first));
      }
    }
    entries.sort((a, b) => b.version.releaseDate.compareTo(a.version.releaseDate));
    return entries;
  }

  Future<void> initialize() async {
    if (_initialized) return;

    final detected = await _platformBridge.detectDevice();
    _device = _overridePlatform != null
        ? DeviceDiagnostics(
            platform: _overridePlatform,
            osVersion: detected.osVersion,
            deviceName: detected.deviceName,
            supportedAbis: detected.supportedAbis,
            hasTouchscreen: _overridePlatform != DevicePlatform.androidTv &&
                _overridePlatform != DevicePlatform.windows,
          )
        : detected;

    await _loadSelfVersion();

    final settings = await _settingsRepository.load();
    _manifestUrl = settings.manifestUrl;
    _useDemoManifest = settings.useDemoManifest;
    _silentInstallWindows = settings.silentInstallWindows;
    _lastSync = settings.lastSync;

    await _loadManifestInternal(forceRemote: false);
    await refreshCacheSize();

    _initialized = true;
    notifyListeners();
  }

  Future<void> _loadSelfVersion() async {
    if (_overrideSelfVersion != null) {
      _selfVersion = _overrideSelfVersion;
      _selfVersionCode = _overrideSelfVersionCode ?? 100;
      return;
    }
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) {
        _selfVersion = info.version;
      }
      final parsedCode = int.tryParse(info.buildNumber);
      if (parsedCode != null && parsedCode > 0) {
        _selfVersionCode = parsedCode;
      }
    } catch (_) {
      _selfVersion = '1.0.0';
      _selfVersionCode = 100;
    }
  }

  Future<void> _loadManifestInternal({required bool forceRemote}) async {
    _isSyncing = true;
    _warningMessage = null;
    notifyListeners();

    try {
      final result = await _manifestRepository.loadManifest(
        url: _manifestUrl,
        useDemoManifest: _useDemoManifest,
        forceRemote: forceRemote,
      );
      _manifest = result.manifest;
      _manifestSource = result.source;
      _lastSync = result.loadedAt;
      _warningMessage = result.warningMessage;

      if (_selectedAppId != null && selectedApp == null) {
        _selectedAppId = null;
      }

      await scanInstalledApps();
    } catch (e) {
      _warningMessage = 'Erro ao carregar manifesto: $e';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> scanInstalledApps() async {
    final apps = filteredApps;
    for (final app in apps) {
      final info = await _platformBridge.getInstalledApp(app);
      _installedByAppId[app.id] = info;
    }
    notifyListeners();
  }

  Future<void> refreshCacheSize() async {
    try {
      _cacheSizeBytes = await _downloadService.getCacheSizeBytes();
    } catch (_) {
      _cacheSizeBytes = 0;
    }
    notifyListeners();
  }

  void selectSection(HubSection section) {
    _selectedSection = section;
    if (section != HubSection.apps) {
      _selectedAppId = null;
    }
    notifyListeners();
  }

  void selectApp(String? appId) {
    _selectedAppId = appId;
    if (appId != null) {
      _selectedSection = HubSection.apps;
    }
    notifyListeners();
  }

  void clearStatusMessage() {
    _statusMessage = null;
    notifyListeners();
  }

  void setStatusMessage(String message) {
    _statusMessage = message;
    notifyListeners();
  }

  Future<void> syncNow() async {
    await _loadManifestInternal(forceRemote: !_useDemoManifest);
    await refreshCacheSize();
  }

  Future<void> updateManifestUrl(String url, {bool switchToRemote = true}) async {
    final trimmed = url.trim();
    _manifestUrl = trimmed;
    await _settingsRepository.setManifestUrl(trimmed);
    if (switchToRemote) {
      _useDemoManifest = false;
      await _settingsRepository.setUseDemoManifest(false);
    }
    await _loadManifestInternal(forceRemote: switchToRemote);
  }

  Future<void> setUseDemoManifest(bool useDemo) async {
    _useDemoManifest = useDemo;
    await _settingsRepository.setUseDemoManifest(useDemo);
    await _loadManifestInternal(forceRemote: !useDemo);
  }

  Future<void> setSilentInstallWindows(bool value) async {
    _silentInstallWindows = value;
    await _settingsRepository.setSilentInstallWindows(value);
    notifyListeners();
  }

  Future<void> clearDownloadCache() async {
    await _downloadService.clearCache();
    _downloadsByAppId.clear();
    await refreshCacheSize();
    _statusMessage = 'Cache de downloads limpo com sucesso.';
    notifyListeners();
  }

  void cancelDownload(String appId) {
    _downloadService.cancel(appId);
  }

  Future<bool> launchApp(ManagedApp app) async {
    final ok = await _platformBridge.launchApp(app);
    _statusMessage = ok
        ? 'Abrindo ${app.name}...'
        : 'Não foi possível abrir ${app.name} neste dispositivo.';
    notifyListeners();
    return ok;
  }

  Future<bool> uninstallForDowngrade(ManagedApp app, AppVersion targetVersion) async {
    _pendingInstall = PendingInstallAction(
      app: app,
      version: targetVersion,
      waitingForUninstall: true,
    );
    final started = await _platformBridge.uninstallApp(app);
    if (!started) {
      _pendingInstall = null;
      _statusMessage = 'Não foi possível abrir o desinstalador para ${app.name}.';
      notifyListeners();
      return false;
    }
    _statusMessage =
        'Desinstale ${app.name} e retorne à FAPPS para continuar com a versão v${targetVersion.version}.';
    notifyListeners();
    return true;
  }

  Future<bool> openInstallPermissionSettings() async {
    return _platformBridge.openInstallPermissionSettings();
  }

  Future<void> onAppResumed() async {
    if (!_initialized) return;
    await scanInstalledApps();

    final pending = _pendingInstall;
    if (pending == null) return;

    if (pending.waitingForPermission && platform.isAndroidFamily) {
      final allowed = await _platformBridge.canRequestPackageInstalls();
      if (allowed && pending.cachedFilePath != null) {
        _pendingInstall = null;
        await _invokePlatformInstall(
          app: pending.app,
          version: pending.version,
          filePath: pending.cachedFilePath!,
        );
      }
      return;
    }

    if (pending.waitingForUninstall) {
      final info = await _platformBridge.getInstalledApp(pending.app);
      _installedByAppId[pending.app.id] = info;
      if (!info.isInstalled) {
        _pendingInstall = null;
        _statusMessage =
            '${pending.app.name} desinstalado! Iniciando instalação da versão v${pending.version.version}...';
        notifyListeners();
        await installVersion(
          pending.app,
          pending.version,
          confirmedDowngrade: true,
        );
      }
    }
  }

  Future<InstallRequestOutcome> installVersion(
    ManagedApp app,
    AppVersion version, {
    bool confirmedDowngrade = false,
  }) async {
    final artifact = version.artifactForPlatform(platform);
    if (artifact == null) {
      _statusMessage = 'Nenhum pacote compatível com ${platform.displayLabel} para v${version.version}.';
      notifyListeners();
      return InstallRequestOutcome.failed;
    }

    final installed = installedInfoFor(app);
    final isTargetDowngrade = isDowngrade(installed: installed, targetVersion: version);
    if (isTargetDowngrade && platform.isAndroidFamily && !confirmedDowngrade) {
      return InstallRequestOutcome.needsDowngradeConfirm;
    }

    final downloadResult = await _downloadService.downloadAndVerify(
      app: app,
      version: version,
      artifact: artifact,
      onProgress: (task) {
        _downloadsByAppId[app.id] = task;
        notifyListeners();
      },
    );

    await refreshCacheSize();

    if (downloadResult.phase != DownloadPhase.readyToInstall || downloadResult.filePath == null) {
      if (downloadResult.errorMessage != null) {
        _statusMessage = downloadResult.errorMessage;
        notifyListeners();
      }
      return InstallRequestOutcome.failed;
    }

    if (platform.isAndroidFamily) {
      final canInstall = await _platformBridge.canRequestPackageInstalls();
      if (!canInstall) {
        _pendingInstall = PendingInstallAction(
          app: app,
          version: version,
          waitingForPermission: true,
          cachedFilePath: downloadResult.filePath,
        );
        notifyListeners();
        return InstallRequestOutcome.needsInstallPermission;
      }
    }

    return _invokePlatformInstall(
      app: app,
      version: version,
      filePath: downloadResult.filePath!,
    );
  }

  Future<InstallRequestOutcome> _invokePlatformInstall({
    required ManagedApp app,
    required AppVersion version,
    required String filePath,
  }) async {
    final artifact = version.artifactForPlatform(platform);
    if (artifact == null) return InstallRequestOutcome.failed;

    _downloadsByAppId[app.id] = DownloadTaskState(
      appId: app.id,
      version: version.version,
      phase: DownloadPhase.installing,
      downloadedBytes: artifact.sizeBytes,
      totalBytes: artifact.sizeBytes,
      filePath: filePath,
    );
    notifyListeners();

    final isSelf = app.isSelf || app.id == _manifest?.selfAppId;
    final result = isSelf
        ? await _platformBridge.selfUpdate(
            selfApp: app,
            version: version,
            artifact: artifact,
            filePath: filePath,
            silent: _silentInstallWindows,
          )
        : await _platformBridge.installPackage(
            app: app,
            version: version,
            artifact: artifact,
            filePath: filePath,
            silent: _silentInstallWindows,
          );

    if (result.status == InstallExecutionStatus.permissionRequired) {
      _pendingInstall = PendingInstallAction(
        app: app,
        version: version,
        waitingForPermission: true,
        cachedFilePath: filePath,
      );
      _downloadsByAppId[app.id] = DownloadTaskState(
        appId: app.id,
        version: version.version,
        phase: DownloadPhase.readyToInstall,
        downloadedBytes: artifact.sizeBytes,
        totalBytes: artifact.sizeBytes,
        filePath: filePath,
      );
      notifyListeners();
      return InstallRequestOutcome.needsInstallPermission;
    }

    if (result.isSuccess) {
      _downloadsByAppId[app.id] = DownloadTaskState(
        appId: app.id,
        version: version.version,
        phase: DownloadPhase.completed,
        downloadedBytes: artifact.sizeBytes,
        totalBytes: artifact.sizeBytes,
        filePath: filePath,
      );
      _statusMessage = result.message ?? 'Instalação de ${app.name} iniciada.';
      await scanInstalledApps();
      return InstallRequestOutcome.started;
    }

    _downloadsByAppId[app.id] = DownloadTaskState(
      appId: app.id,
      version: version.version,
      phase: DownloadPhase.error,
      filePath: filePath,
      errorMessage: result.message,
    );
    _statusMessage = result.message ?? 'Falha ao instalar ${app.name}.';
    notifyListeners();
    return InstallRequestOutcome.failed;
  }

  Future<InstallRequestOutcome> triggerSelfUpdate() async {
    final self = selfApp;
    final latest = latestSelfVersion;
    if (self == null || latest == null) return InstallRequestOutcome.failed;
    return installVersion(self, latest, confirmedDowngrade: false);
  }

  Future<void> updateAll() async {
    if (_isUpdatingAll) return;
    final queue = List<ManagedApp>.from(appsWithUpdates);
    if (queue.isEmpty && !selfUpdateAvailable) return;

    _isUpdatingAll = true;
    notifyListeners();

    try {
      for (final app in queue) {
        final latest = app.latestVersionForPlatform(platform);
        if (latest == null) continue;
        final outcome = await installVersion(app, latest);
        if (outcome == InstallRequestOutcome.needsInstallPermission) {
          break;
        }
      }
      if (selfUpdateAvailable) {
        await triggerSelfUpdate();
      }
    } finally {
      _isUpdatingAll = false;
      notifyListeners();
    }
  }
}
