import '../../domain/models/device_platform.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';

enum InstallExecutionStatus {
  started,
  completed,
  permissionRequired,
  failed,
}

class InstallExecutionResult {
  const InstallExecutionResult({
    required this.status,
    this.message,
  });

  final InstallExecutionStatus status;
  final String? message;

  bool get isSuccess =>
      status == InstallExecutionStatus.started ||
      status == InstallExecutionStatus.completed;
}

abstract interface class PlatformBridge {
  Future<DeviceDiagnostics> detectDevice();

  Future<InstalledAppInfo> getInstalledApp(ManagedApp app);

  Future<InstallExecutionResult> installPackage({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  });

  Future<bool> launchApp(ManagedApp app);

  Future<bool> uninstallApp(ManagedApp app);

  Future<bool> canRequestPackageInstalls();

  Future<bool> openInstallPermissionSettings();

  Future<InstallExecutionResult> selfUpdate({
    required ManagedApp selfApp,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  });
}
