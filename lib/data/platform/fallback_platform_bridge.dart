import 'dart:io';

import '../../domain/models/device_platform.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import 'platform_bridge.dart';

class FallbackPlatformBridge implements PlatformBridge {
  @override
  Future<DeviceDiagnostics> detectDevice() async {
    return DeviceDiagnostics(
      platform: DevicePlatform.other,
      osVersion: Platform.operatingSystemVersion,
      deviceName: Platform.localHostname.isEmpty ? 'Host Local' : Platform.localHostname,
      supportedAbis: const [],
      hasTouchscreen: false,
    );
  }

  @override
  Future<InstalledAppInfo> getInstalledApp(ManagedApp app) async {
    return InstalledAppInfo.notInstalled;
  }

  @override
  Future<InstallExecutionResult> installPackage({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) async {
    return const InstallExecutionResult(
      status: InstallExecutionStatus.failed,
      message: 'Instalação nativa disponível apenas em Windows, Android e Android TV.',
    );
  }

  @override
  Future<bool> launchApp(ManagedApp app) async => false;

  @override
  Future<bool> uninstallApp(ManagedApp app) async => false;

  @override
  Future<bool> canRequestPackageInstalls() async => true;

  @override
  Future<bool> openInstallPermissionSettings() async => false;

  @override
  Future<InstallExecutionResult> selfUpdate({
    required ManagedApp selfApp,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) async {
    return const InstallExecutionResult(
      status: InstallExecutionStatus.failed,
      message: 'Auto-atualização nativa disponível apenas em Windows, Android e Android TV.',
    );
  }
}
