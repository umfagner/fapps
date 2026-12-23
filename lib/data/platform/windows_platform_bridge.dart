import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:win32_registry/win32_registry.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/device_platform.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import 'platform_bridge.dart';

class WindowsPlatformBridge implements PlatformBridge {
  @override
  Future<DeviceDiagnostics> detectDevice() async {
    final hostname = Platform.localHostname;
    final osVersion = Platform.operatingSystemVersion;
    return DeviceDiagnostics(
      platform: DevicePlatform.windows,
      osVersion: osVersion.isEmpty ? 'Windows' : osVersion,
      deviceName: hostname.isEmpty ? 'Windows PC' : hostname,
      supportedAbis: const ['x86_64'],
      hasTouchscreen: false,
    );
  }

  @override
  Future<InstalledAppInfo> getInstalledApp(ManagedApp app) async {
    if (!Platform.isWindows) return InstalledAppInfo.notInstalled;

    // 1. Chave própria da central no registro do usuário (HKCU\Software\FAPPS\Apps\<id>)
    final customReg = _readFappsRegistryKey(app);
    if (customReg != null) return customReg;

    // 2. Registro padrão de desinstalação do Windows (HKLM / WOW6432Node / HKCU)
    final uninstallReg = _readWindowsUninstallRegistry(app);
    if (uninstallReg != null) return uninstallReg;

    // 3. Arquivo de controle version.json no diretório de instalação
    final dirInfo = await _readVersionFile(app);
    if (dirInfo != null) return dirInfo;

    // 4. Armazenamento JSON local gerenciado pela central
    final localStore = await _readLocalStoreEntry(app.id);
    if (localStore != null) return localStore;

    return InstalledAppInfo.notInstalled;
  }

  InstalledAppInfo? _readFappsRegistryKey(ManagedApp app) {
    final subPath = (app.identifiers.windowsRegistryKey?.isNotEmpty == true)
        ? app.identifiers.windowsRegistryKey!
        : '${AppConstants.windowsRegistryAppsRoot}\\${app.id}';
    for (final hive in [CURRENT_USER, LOCAL_MACHINE]) {
      try {
        final key = hive.open(subPath);
        try {
          final version = key.getString('DisplayVersion') ?? key.getString('Version');
          final versionCode = key.getInt('VersionCode');
          final installPath = key.getString('InstallLocation');
          final exePath = key.getString('ExecutablePath');
          final uninstall = key.getString('UninstallString');
          if (version != null && version.isNotEmpty) {
            return InstalledAppInfo(
              isInstalled: true,
              versionName: version,
              versionCode: versionCode,
              installPath: installPath,
              executablePath: exePath,
              uninstallCommand: uninstall,
              detectionSource: 'Registro do Windows',
            );
          }
        } finally {
          key.close();
        }
      } catch (_) {
        // Chave ausente ou sem permissão — continua para o próximo fallback.
      }
    }
    return null;
  }

  InstalledAppInfo? _readWindowsUninstallRegistry(ManagedApp app) {
    final displayName = app.identifiers.windowsDisplayName ?? app.name;
    final targetLower = displayName.toLowerCase();
    final idLower = app.id.toLowerCase();

    final locations = [
      (LOCAL_MACHINE, r'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'),
      (LOCAL_MACHINE, r'SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'),
      (CURRENT_USER, r'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'),
    ];

    for (final (hive, path) in locations) {
      try {
        final root = hive.open(path);
        try {
          for (final subkeyName in root.keys) {
            RegistryKey? subkey;
            try {
              subkey = root.open(subkeyName);
              final name = subkey.getString('DisplayName')?.trim() ?? '';
              if (name.isEmpty) continue;
              final nameLower = name.toLowerCase();
              final matches = nameLower == targetLower ||
                  nameLower.contains(targetLower) ||
                  subkeyName.toLowerCase() == idLower;
              if (!matches) continue;

              final version = subkey.getString('DisplayVersion')?.trim();
              if (version == null || version.isEmpty) continue;

              final installLoc = subkey.getString('InstallLocation');
              final exeName = app.identifiers.windowsExecutable;
              String? exePath;
              if (installLoc != null && installLoc.isNotEmpty && exeName != null && exeName.isNotEmpty) {
                final candidate = p.join(installLoc, exeName);
                if (File(candidate).existsSync()) {
                  exePath = candidate;
                }
              }

              return InstalledAppInfo(
                isInstalled: true,
                versionName: version,
                installPath: installLoc,
                executablePath: exePath,
                uninstallCommand: subkey.getString('UninstallString'),
                detectionSource: 'Registro Uninstall',
              );
            } catch (_) {
              // Ignora subchave ilegível individual.
            } finally {
              subkey?.close();
            }
          }
        } finally {
          root.close();
        }
      } catch (_) {
        // Ignora hive inacessível.
      }
    }
    return null;
  }

  Future<InstalledAppInfo?> _readVersionFile(ManagedApp app) async {
    final installDir = _expandWindowsEnv(app.identifiers.windowsInstallDir);
    if (installDir == null || installDir.isEmpty) return null;

    final fileName = (app.identifiers.windowsVersionFile?.isNotEmpty == true)
        ? app.identifiers.windowsVersionFile!
        : 'version.json';
    final versionFile = File(p.join(installDir, fileName));
    if (!versionFile.existsSync()) return null;

    try {
      final raw = jsonDecode(await versionFile.readAsString());
      if (raw is! Map<String, dynamic>) return null;
      final version = raw['version'] as String?;
      if (version == null || version.isEmpty) return null;

      final exeName = raw['executable'] as String? ?? app.identifiers.windowsExecutable;
      final exePath = (exeName != null && exeName.isNotEmpty) ? p.join(installDir, exeName) : null;

      return InstalledAppInfo(
        isInstalled: true,
        versionName: version,
        versionCode: (raw['versionCode'] as num?)?.toInt(),
        installPath: installDir,
        executablePath: exePath,
        detectionSource: 'Arquivo version.json',
      );
    } catch (_) {
      return null;
    }
  }

  Future<File> _localStoreFile() async {
    final support = await getApplicationSupportDirectory();
    if (!support.existsSync()) {
      await support.create(recursive: true);
    }
    return File(p.join(support.path, AppConstants.windowsInstalledStoreFile));
  }

  Future<Map<String, dynamic>> _loadLocalStore() async {
    final file = await _localStoreFile();
    if (!file.existsSync()) return {};
    try {
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  Future<InstalledAppInfo?> _readLocalStoreEntry(String appId) async {
    final store = await _loadLocalStore();
    final entry = store[appId];
    if (entry is! Map<String, dynamic>) return null;
    final version = entry['version'] as String?;
    if (version == null || version.isEmpty) return null;

    final installPath = entry['installPath'] as String?;
    if (installPath != null && installPath.isNotEmpty && !Directory(installPath).existsSync()) {
      return null;
    }

    return InstalledAppInfo(
      isInstalled: true,
      versionName: version,
      versionCode: (entry['versionCode'] as num?)?.toInt(),
      installPath: installPath,
      executablePath: entry['executablePath'] as String?,
      detectionSource: 'Controle local FAPPS',
    );
  }

  Future<void> _recordInstalledApp({
    required ManagedApp app,
    required AppVersion version,
    required String? installPath,
    required String? executablePath,
  }) async {
    // Escreve na chave do usuário no Registro
    final subPath = (app.identifiers.windowsRegistryKey?.isNotEmpty == true)
        ? app.identifiers.windowsRegistryKey!
        : '${AppConstants.windowsRegistryAppsRoot}\\${app.id}';
    try {
      final key = CURRENT_USER.create(subPath);
      try {
        key.setValue('DisplayName', StringValue(app.name));
        key.setValue('DisplayVersion', StringValue(version.version));
        key.setValue('VersionCode', DwordValue(version.versionCode));
        if (installPath != null && installPath.isNotEmpty) {
          key.setValue('InstallLocation', StringValue(installPath));
        }
        if (executablePath != null && executablePath.isNotEmpty) {
          key.setValue('ExecutablePath', StringValue(executablePath));
        }
      } finally {
        key.close();
      }
    } catch (_) {
      // Continua para salvar no JSON local mesmo se o Registro falhar.
    }

    // Espelha no JSON local da central
    final store = await _loadLocalStore();
    store[app.id] = {
      'version': version.version,
      'versionCode': version.versionCode,
      'installPath': installPath,
      'executablePath': executablePath,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    final file = await _localStoreFile();
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(store));
  }

  String? _expandWindowsEnv(String? rawPath) {
    if (rawPath == null || rawPath.isEmpty) return null;
    final env = Platform.environment;
    return rawPath.replaceAllMapped(RegExp(r'%([^%]+)%'), (match) {
      final key = match.group(1) ?? '';
      return env[key] ?? env[key.toUpperCase()] ?? match.group(0)!;
    });
  }

  @override
  Future<InstallExecutionResult> installPackage({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) async {
    if (!Platform.isWindows) {
      return const InstallExecutionResult(
        status: InstallExecutionStatus.failed,
        message: 'Instalação Windows disponível apenas no sistema operacional Windows.',
      );
    }

    final file = File(filePath);
    if (!file.existsSync()) {
      return InstallExecutionResult(
        status: InstallExecutionStatus.failed,
        message: 'Instalador não encontrado: $filePath',
      );
    }

    try {
      final installDir = _expandWindowsEnv(app.identifiers.windowsInstallDir);
      final exeName = app.identifiers.windowsExecutable;
      final expectedExe =
          (installDir != null && exeName != null) ? p.join(installDir, exeName) : null;

      switch (artifact.installerType) {
        case InstallerType.zip:
          if (installDir == null || installDir.isEmpty) {
            return const InstallExecutionResult(
              status: InstallExecutionStatus.failed,
              message: 'Diretório de instalação não definido no manifesto para pacote .zip.',
            );
          }
          final target = Directory(installDir);
          if (!target.existsSync()) {
            await target.create(recursive: true);
          }
          await extractFileToDisk(filePath, installDir);

          final versionFileName = (app.identifiers.windowsVersionFile?.isNotEmpty == true)
              ? app.identifiers.windowsVersionFile!
              : 'version.json';
          await File(p.join(installDir, versionFileName)).writeAsString(
            const JsonEncoder.withIndent('  ').convert({
              'id': app.id,
              'name': app.name,
              'version': version.version,
              'versionCode': version.versionCode,
              'executable': exeName,
              'installedAt': DateTime.now().toIso8601String(),
            }),
          );
          await _recordInstalledApp(
            app: app,
            version: version,
            installPath: installDir,
            executablePath: expectedExe,
          );
          return InstallExecutionResult(
            status: InstallExecutionStatus.completed,
            message: '${app.name} v${version.version} extraído e instalado em $installDir.',
          );

        case InstallerType.msi:
          final args = silent
              ? ['/i', filePath, ... (artifact.silentArgs.isNotEmpty ? artifact.silentArgs : ['/qn', '/norestart'])]
              : ['/i', filePath];
          final process = await Process.run('msiexec.exe', args);
          if (process.exitCode == 0) {
            await _recordInstalledApp(
              app: app,
              version: version,
              installPath: installDir,
              executablePath: expectedExe,
            );
            return InstallExecutionResult(
              status: InstallExecutionStatus.completed,
              message: '${app.name} v${version.version} instalado com sucesso.',
            );
          }
          return InstallExecutionResult(
            status: InstallExecutionStatus.failed,
            message: 'msiexec retornou código ${process.exitCode}.',
          );

        case InstallerType.exe:
        case InstallerType.apk:
        case InstallerType.unknown:
          final args = silent ? artifact.silentArgs : const <String>[];
          if (silent && args.isNotEmpty) {
            final process = await Process.run(filePath, args);
            if (process.exitCode == 0) {
              await _recordInstalledApp(
                app: app,
                version: version,
                installPath: installDir,
                executablePath: expectedExe,
              );
              return InstallExecutionResult(
                status: InstallExecutionStatus.completed,
                message: '${app.name} v${version.version} instalado silenciosamente.',
              );
            }
            return InstallExecutionResult(
              status: InstallExecutionStatus.failed,
              message: 'Instalador retornou código ${process.exitCode}.',
            );
          } else {
            await Process.start(filePath, args, mode: ProcessStartMode.detached);
            return const InstallExecutionResult(
              status: InstallExecutionStatus.started,
              message: 'Instalador iniciado. Conclua a instalação e clique em sincronizar.',
            );
          }
      }
    } catch (e) {
      return InstallExecutionResult(
        status: InstallExecutionStatus.failed,
        message: 'Erro ao executar instalador no Windows: $e',
      );
    }
  }

  @override
  Future<bool> launchApp(ManagedApp app) async {
    if (!Platform.isWindows) return false;
    final info = await getInstalledApp(app);
    String? exe = info.executablePath;
    if (exe == null || !File(exe).existsSync()) {
      final dir = _expandWindowsEnv(app.identifiers.windowsInstallDir);
      final name = app.identifiers.windowsExecutable;
      if (dir != null && name != null) {
        final candidate = p.join(dir, name);
        if (File(candidate).existsSync()) exe = candidate;
      }
    }
    if (exe == null || !File(exe).existsSync()) return false;

    try {
      await Process.start(exe, const [], mode: ProcessStartMode.detached);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> uninstallApp(ManagedApp app) async {
    if (!Platform.isWindows) return false;
    final info = await getInstalledApp(app);
    final cmd = info.uninstallCommand;
    if (cmd == null || cmd.isEmpty) return false;
    try {
      await Process.start('cmd.exe', ['/c', cmd], mode: ProcessStartMode.detached);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> canRequestPackageInstalls() async => true;

  @override
  Future<bool> openInstallPermissionSettings() async => true;

  @override
  Future<InstallExecutionResult> selfUpdate({
    required ManagedApp selfApp,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) async {
    if (!Platform.isWindows) {
      return const InstallExecutionResult(
        status: InstallExecutionStatus.failed,
        message: 'Auto-atualização Windows disponível apenas no Windows.',
      );
    }

    try {
      final args = silent && artifact.silentArgs.isNotEmpty
          ? artifact.silentArgs
          : const <String>[];
      await Process.start(
        filePath,
        args,
        mode: ProcessStartMode.detached,
      );
      return InstallExecutionResult(
        status: InstallExecutionStatus.started,
        message:
            'Atualizador FAPPS v${version.version} iniciado. O aplicativo será atualizado e pode ser reiniciado pelo instalador.',
      );
    } catch (e) {
      return InstallExecutionResult(
        status: InstallExecutionStatus.failed,
        message: 'Falha ao iniciar auto-atualização: $e',
      );
    }
  }
}
