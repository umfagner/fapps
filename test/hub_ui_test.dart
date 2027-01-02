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
  SharedPreferences.setMockInitialValues({
    'fapps.use_demo_manifest': true,
  });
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

  testWidgets('Desktop Windows view renders self-update banner, FanuerFlix, and FontasPro',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(
      platform: DevicePlatform.windows,
      selfVersion: '1.0.0',
      selfVersionCode: 100,
    );

    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    // Banner de auto-atualização da própria central (1.0.0 -> 1.1.0)
    expect(find.text('Nova versão da Central FAPPS disponível'), findsOneWidget);
    expect(find.text('Atualizar Tudo'), findsOneWidget);

    // FanuerFlix, Fexto, Fideo, FontasPJ e FontasPro aparecem no Windows e abrem detalhes com botão Instalar
    expect(find.text('FanuerFlix'), findsWidgets);
    expect(find.text('Fexto'), findsWidgets);
    expect(find.text('Fideo'), findsWidgets);
    expect(find.text('FontasPJ'), findsWidgets);
    expect(find.text('FontasPro'), findsWidgets);
    final fontasPro = find.text('FontasPro').first;
    await tester.ensureVisible(fontasPro);
    await tester.pumpAndSettle();
    await tester.tap(fontasPro);
    await tester.pumpAndSettle();
    expect(find.text('Instalar'), findsOneWidget);
  });

  testWidgets('Android TV filters to FanuerFlix TV package and supports D-Pad focus',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(
      platform: DevicePlatform.androidTv,
      selfVersion: '1.2.0',
      selfVersionCode: 120,
      installedMap: const {
        'fanuerflix': InstalledAppInfo(
          isInstalled: true,
          versionName: '1.7.0',
          versionCode: 20,
          detectionSource: 'PackageManager',
        ),
      },
    );

    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    // Filtro Android TV exibe FanuerFlix e FanuerFlix Lite
    expect(find.text('ANDROID TV'), findsOneWidget);
    expect(find.text('FanuerFlix'), findsWidgets);
    expect(find.text('FanuerFlix Lite'), findsWidgets);
    expect(find.text('Fexto'), findsNothing);
    expect(find.text('Fideo'), findsNothing);
    expect(find.text('FontasPJ'), findsNothing);
    expect(find.text('FontasPro'), findsNothing);
    expect(find.text('Fontas'), findsNothing);
    expect(find.text('Freino'), findsNothing);

    // Simula navegação D-Pad seta para baixo
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    // Abre detalhes e verifica botão Abrir + pacote Android TV + 16 versões
    final fanuerItem = find.text('FanuerFlix').first;
    await tester.ensureVisible(fanuerItem);
    await tester.tap(fanuerItem);
    await tester.pumpAndSettle();
    expect(find.text('Abrir'), findsOneWidget);
    expect(find.text('com.streamflix.iptv.tv'), findsOneWidget);
    expect(find.text('Versões (16)'), findsOneWidget);
  });

  testWidgets('Mobile view lists all 8 catalog apps, supports rollback dialog, and opens Settings',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(
      platform: DevicePlatform.androidMobile,
      selfVersion: '1.3.0',
      selfVersionCode: 130,
      installedMap: const {
        'fanuerflix': InstalledAppInfo(
          isInstalled: true,
          versionName: '1.7.0',
          versionCode: 20,
          detectionSource: 'PackageManager',
        ),
      },
    );
    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('ATUALIZAÇÕES DISPONÍVEIS'), findsOneWidget);
    expect(find.text('FanuerFlix'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('FanuerFlix Lite'), 220);
    expect(find.text('FanuerFlix Lite'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fexto'), 220);
    expect(find.text('Fexto'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fideo'), 220);
    expect(find.text('Fideo'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fifras'), 220);
    expect(find.text('Fifras'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fontas'), 220);
    expect(find.text('Fontas'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('FontasPJ'), 220);
    expect(find.text('FontasPJ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Freino'), 220);
    expect(find.text('Freino'), findsOneWidget);

    // Abre FanuerFlix -> Versões (15) -> Fazer Downgrade para versão anterior
    await tester.scrollUntilVisible(find.text('FanuerFlix'), -260);
    await tester.ensureVisible(find.text('FanuerFlix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FanuerFlix'));
    await tester.pumpAndSettle();
    expect(find.text('com.streamflix.iptv'), findsOneWidget);

    final versionsTab = find.text('Versões (15)');
    await tester.ensureVisible(versionsTab);
    await tester.tap(versionsTab);
    await tester.pumpAndSettle();

    final downgradeBtn = find.text('Fazer Downgrade').first;
    await tester.ensureVisible(downgradeBtn);
    await tester.tap(downgradeBtn);
    await tester.pumpAndSettle();
    expect(find.text('Downgrade no Android'), findsOneWidget);

    // Fecha diálogo, volta e navega até Ajustes
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    final backBtn = find.text('Voltar');
    await tester.ensureVisible(backBtn);
    await tester.tap(backBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    expect(find.text('Manifesto Remoto (manifest.json)'), findsOneWidget);
    expect(find.text('Salvar e Sincronizar'), findsOneWidget);
  });

  testWidgets('App detail displays preview gallery, highlights, and opens/closes lightbox',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = _createController(
      platform: DevicePlatform.windows,
      selfVersion: '1.3.0',
      selfVersionCode: 130,
    );

    await tester.pumpWidget(FappsApp(controller: controller, skipSplashDelay: true));
    await tester.pump();
    await tester.pumpAndSettle();

    // Abre detalhes do FanuerFlix pela barra lateral
    await tester.tap(find.text('FanuerFlix').first);
    await tester.pumpAndSettle();

    expect(find.text('Prévia das Telas'), findsOneWidget);
    expect(find.text('PRÉVIA ILUSTRATIVA'), findsOneWidget);
    expect(find.text('Principais recursos'), findsOneWidget);
    expect(find.text('Início e Destaques'), findsWidgets);

    // Abre o visualizador em tela cheia (Lightbox) clicando no 1º card da plataforma Windows
    final firstShot = find.text('Detalhes de Séries e Canais ao Vivo').last;
    await tester.ensureVisible(firstShot);
    await tester.pumpAndSettle();
    await tester.tap(firstShot);
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Fechar'), findsOneWidget);

    // Navega para a segunda imagem
    await tester.tap(find.text('Próxima'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    // Fecha o lightbox
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsNothing);
  });
}
