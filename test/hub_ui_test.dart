import 'dart:io';

import 'package:fapps/core/theme/fapps_theme.dart';
import 'package:fapps/core/theme/fapps_tokens.dart';
import 'package:fapps/data/platform/platform_bridge.dart';
import 'package:fapps/data/repositories/manifest_repository.dart';
import 'package:fapps/data/repositories/settings_repository.dart';
import 'package:fapps/data/services/download_service.dart';
import 'package:fapps/domain/models/device_platform.dart';
import 'package:fapps/domain/models/installed_app_info.dart';
import 'package:fapps/domain/models/manifest_models.dart';
import 'package:fapps/main.dart';
import 'package:fapps/presentation/state/hub_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePlatformBridge implements PlatformBridge {
  _FakePlatformBridge({
    required this.platform,
    this.installedMap = const {},
  });

  final DevicePlatform platform;
  final Map<String, InstalledAppInfo> installedMap;
  bool uninstallCalled = false;

  @override
  Future<DeviceDiagnostics> detectDevice() async {
    return DeviceDiagnostics(
      platform: platform,
      osVersion: platform.isTv ? 'Android TV 14' : 'Windows 11',
      deviceName: 'Test Device',
      supportedAbis: const ['arm64-v8a'],
      hasTouchscreen: platform == DevicePlatform.androidMobile,
    );
  }

  @override
  Future<InstalledAppInfo> getInstalledApp(ManagedApp app) async {
    return installedMap[app.id] ?? InstalledAppInfo.notInstalled;
  }

  @override
  Future<InstallExecutionResult> installPackage({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) async {
    return const InstallExecutionResult(status: InstallExecutionStatus.started);
  }

  @override
  Future<bool> launchApp(ManagedApp app) async => true;

  @override
  Future<bool> uninstallApp(ManagedApp app) async {
    uninstallCalled = true;
    return true;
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
    return const InstallExecutionResult(status: InstallExecutionStatus.started);
  }
}

class _FakeDownloadService extends DownloadService {
  @override
  Future<int> getCacheSizeBytes() async => 0;

  @override
  Future<void> clearCache() async {}
}

late final String _manifestJson;

HubController _createController({
  required DevicePlatform platform,
  Map<String, InstalledAppInfo> installedMap = const {},
  String selfVersion = '1.0.0',
  int selfVersionCode = 100,
}) {
  SharedPreferences.setMockInitialValues({});
  final settingsRepo = SettingsRepository();
  final manifestRepo = ManifestRepository(
    settingsRepository: settingsRepo,
    assetLoader: (_) async => _manifestJson,
  );

  return HubController(
    platformBridge: _FakePlatformBridge(platform: platform, installedMap: installedMap),
    settingsRepository: settingsRepo,
    manifestRepository: manifestRepo,
    downloadService: _FakeDownloadService(),
    overridePlatform: platform,
    overrideSelfVersion: selfVersion,
    overrideSelfVersionCode: selfVersionCode,
  );
}

void main() {
  setUpAll(() {
    _manifestJson = File('manifest.json').readAsStringSync();
  });

  test('FappsTheme applies exact Brand Kit colors', () {
    final theme = FappsTheme.dark();
    expect(theme.scaffoldBackgroundColor, FappsColors.deepBlack);
    expect(theme.colorScheme.primary, FappsColors.sophisticatedRed);
    expect(theme.colorScheme.surface, FappsColors.darkCharcoal);
    expect(theme.colorScheme.onPrimary, FappsColors.pureWhite);
  });

  testWidgets('Desktop Windows view renders sidebar, self-update banner, and version rollback tab',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(
      platform: DevicePlatform.windows,
      installedMap: const {
        'cinestream-pro': InstalledAppInfo(
          isInstalled: true,
          versionName: '3.1.4',
          versionCode: 314,
          detectionSource: 'Registro do Windows',
        ),
        'syncvault': InstalledAppInfo(
          isInstalled: true,
          versionName: '2.4.1',
          versionCode: 241,
          detectionSource: 'Registro do Windows',
        ),
      },
    );

    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    // Banner de auto-atualização da própria central (1.0.0 -> 1.1.0)
    expect(find.text('Nova versão da Central FAPPS disponível'), findsOneWidget);
    expect(find.text('Atualizar Tudo'), findsOneWidget);

    // Ambos apps aparecem no Windows
    expect(find.text('CineStream Pro'), findsWidgets);
    expect(find.text('SyncVault'), findsWidgets);

    // Seleciona CineStream Pro e abre aba Versões
    final cineItem = find.text('CineStream Pro').first;
    await tester.ensureVisible(cineItem);
    await tester.tap(cineItem);
    await tester.pumpAndSettle();

    expect(find.text('Atualizar'), findsOneWidget);
    final versionsTab = find.text('Versões (3)');
    await tester.ensureVisible(versionsTab);
    await tester.tap(versionsTab);
    await tester.pumpAndSettle();

    expect(find.text('v3.2.0'), findsWidgets);
    expect(find.text('v3.1.4'), findsWidgets);
    expect(find.text('v3.0.0'), findsOneWidget);
    expect(find.text('Versão Atual'), findsOneWidget);
    expect(find.text('Fazer Downgrade'), findsOneWidget);
  });

  testWidgets('Android TV filters out SyncVault, supports D-Pad focus, and warns on downgrade',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(
      platform: DevicePlatform.androidTv,
      installedMap: const {
        'cinestream-pro': InstalledAppInfo(
          isInstalled: true,
          versionName: '3.2.0',
          versionCode: 320,
          detectionSource: 'PackageManager',
        ),
      },
    );

    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    // Filtro de plataforma Android TV exclui SyncVault
    expect(find.text('ANDROID TV'), findsOneWidget);
    expect(find.text('CineStream Pro'), findsWidgets);
    expect(find.text('SyncVault'), findsNothing);

    // Simula navegação D-Pad seta para baixo
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    // Seleciona CineStream Pro e checa botão Abrir (já atualizado)
    final cineItem = find.text('CineStream Pro').first;
    await tester.ensureVisible(cineItem);
    await tester.tap(cineItem);
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);

    // Abre aba Versões e aciona Downgrade
    final versionsTab = find.text('Versões (3)');
    await tester.ensureVisible(versionsTab);
    await tester.tap(versionsTab);
    await tester.pumpAndSettle();

    final downgradeBtn = find.text('Fazer Downgrade').first;
    await tester.ensureVisible(downgradeBtn);
    await tester.tap(downgradeBtn);
    await tester.pumpAndSettle();

    // Exibe aviso de desinstalação no Android
    expect(find.text('Downgrade no Android'), findsOneWidget);
    expect(find.text('Desinstalar Primeiro'), findsOneWidget);
  });

  testWidgets('Mobile view shows Brand Kit hero card and Settings manifest URL input',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(platform: DevicePlatform.androidMobile);
    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('ATUALIZAÇÕES DISPONÍVEIS'), findsOneWidget);
    expect(find.text('Atualizar Tudo'), findsOneWidget);
    expect(find.text('CineStream Pro'), findsOneWidget);

    // Navega até Ajustes
    final settingsNav = find.text('Ajustes');
    await tester.ensureVisible(settingsNav);
    await tester.tap(settingsNav);
    await tester.pumpAndSettle();

    expect(find.text('Manifesto Remoto (manifest.json)'), findsOneWidget);
    expect(find.text('Salvar e Sincronizar'), findsOneWidget);
  });
}
