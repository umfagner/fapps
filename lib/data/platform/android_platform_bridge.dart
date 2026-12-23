import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/device_platform.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import 'platform_bridge.dart';

class AndroidPlatformBridge implements PlatformBridge {
  AndroidPlatformBridge({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(AppConstants.platformChannel);

  final MethodChannel _channel;
  DevicePlatform _detectedPlatform = DevicePlatform.androidMobile;

  @override
  Future<DeviceDiagnostics> detectDevice() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getDeviceInfo');
      if (raw == null) {
        _detectedPlatform = DevicePlatform.androidMobile;
        return const DeviceDiagnostics(
          platform: DevicePlatform.androidMobile,
          osVersion: 'Android',
          deviceName: 'Dispositivo Android',
        );
      }

      final isTv = raw['isTv'] == true;
      final isTablet = raw['isTablet'] == true;
      final platform = isTv
          ? DevicePlatform.androidTv
          : (isTablet ? DevicePlatform.androidTablet : DevicePlatform.androidMobile);
      _detectedPlatform = platform;

      final manufacturer = (raw['manufacturer'] as String?) ?? '';
      final model = (raw['model'] as String?) ?? 'Android';
      final osVersion = (raw['osVersion'] as String?) ?? 'Android';
      final abis = (raw['supportedAbis'] as List?)?.whereType<String>().toList() ?? const [];
      final hasTouch = raw['hasTouchscreen'] != false;

      return DeviceDiagnostics(
        platform: platform,
        osVersion: osVersion,
        deviceName: manufacturer.isEmpty ? model : '$manufacturer $model',
        supportedAbis: abis,
        hasTouchscreen: hasTouch,
      );
    } on PlatformException {
      _detectedPlatform = DevicePlatform.androidMobile;
      return const DeviceDiagnostics(
        platform: DevicePlatform.androidMobile,
        osVersion: 'Android',
        deviceName: 'Dispositivo Android',
      );
    }
  }

  @override
  Future<InstalledAppInfo> getInstalledApp(ManagedApp app) async {
    final packageName = app.identifiers.androidPackageFor(_detectedPlatform);
    if (packageName == null || packageName.isEmpty) {
      return InstalledAppInfo.notInstalled;
    }

    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getInstalledApp',
        {'packageName': packageName},
      );
      if (raw == null || raw['installed'] != true) {
        return InstalledAppInfo.notInstalled;
      }

      return InstalledAppInfo(
        isInstalled: true,
        versionName: raw['versionName'] as String?,
        versionCode: (raw['versionCode'] as num?)?.toInt(),
        detectionSource: 'PackageManager',
      );
    } on PlatformException {
      return InstalledAppInfo.notInstalled;
    }
  }

  @override
  Future<InstallExecutionResult> installPackage({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'installApk',
        {'filePath': filePath},
      );
      final status = (raw?['status'] as String?) ?? 'failed';
      final message = raw?['message'] as String?;

      switch (status) {
        case 'started':
          return InstallExecutionResult(
            status: InstallExecutionStatus.started,
            message: message ?? 'Instalador nativo aberto.',
          );
        case 'permissionRequired':
          return InstallExecutionResult(
            status: InstallExecutionStatus.permissionRequired,
            message: message ?? 'Permissão de instalação necessária.',
          );
        default:
          return InstallExecutionResult(
            status: InstallExecutionStatus.failed,
            message: message ?? 'Falha ao iniciar instalação do APK.',
          );
      }
    } on PlatformException catch (e) {
      return InstallExecutionResult(
        status: InstallExecutionStatus.failed,
        message: 'Erro nativo ao instalar APK: ${e.message ?? e.code}',
      );
    }
  }

  @override
  Future<bool> launchApp(ManagedApp app) async {
    final packageName = app.identifiers.androidPackageFor(_detectedPlatform);
    if (packageName == null || packageName.isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'launchApp',
            {'packageName': packageName},
          ) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> uninstallApp(ManagedApp app) async {
    final packageName = app.identifiers.androidPackageFor(_detectedPlatform);
    if (packageName == null || packageName.isEmpty) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'uninstallApp',
            {'packageName': packageName},
          ) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> canRequestPackageInstalls() async {
    try {
      return await _channel.invokeMethod<bool>('canRequestPackageInstalls') ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> openInstallPermissionSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openInstallPermissionSettings') ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<InstallExecutionResult> selfUpdate({
    required ManagedApp selfApp,
    required AppVersion version,
    required PlatformArtifact artifact,
    required String filePath,
    required bool silent,
  }) {
    return installPackage(
      app: selfApp,
      version: version,
      artifact: artifact,
      filePath: filePath,
      silent: silent,
    );
  }
}
