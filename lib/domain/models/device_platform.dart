enum DevicePlatform {
  windows,
  androidMobile,
  androidTablet,
  androidTv,
  other;

  /// Chave usada dentro de `manifest.json` (campo `platforms` e `artifacts`).
  String get manifestPlatformKey {
    switch (this) {
      case DevicePlatform.windows:
        return 'windows';
      case DevicePlatform.androidMobile:
      case DevicePlatform.androidTablet:
        return 'android';
      case DevicePlatform.androidTv:
        return 'android_tv';
      case DevicePlatform.other:
        return 'windows';
    }
  }

  String get displayLabel {
    switch (this) {
      case DevicePlatform.windows:
        return 'Windows PC';
      case DevicePlatform.androidMobile:
        return 'Android Mobile';
      case DevicePlatform.androidTablet:
        return 'Android Tablet';
      case DevicePlatform.androidTv:
        return 'Android TV';
      case DevicePlatform.other:
        return 'Desktop (Prévia)';
    }
  }

  String get shortLabel {
    switch (this) {
      case DevicePlatform.windows:
        return 'WINDOWS';
      case DevicePlatform.androidMobile:
        return 'ANDROID';
      case DevicePlatform.androidTablet:
        return 'TABLET';
      case DevicePlatform.androidTv:
        return 'ANDROID TV';
      case DevicePlatform.other:
        return 'DESKTOP';
    }
  }

  bool get isAndroidFamily =>
      this == DevicePlatform.androidMobile ||
      this == DevicePlatform.androidTablet ||
      this == DevicePlatform.androidTv;

  bool get isTv => this == DevicePlatform.androidTv;

  bool get isDesktop => this == DevicePlatform.windows || this == DevicePlatform.other;
}

class DeviceDiagnostics {
  const DeviceDiagnostics({
    required this.platform,
    required this.osVersion,
    required this.deviceName,
    this.supportedAbis = const [],
    this.hasTouchscreen = true,
  });

  final DevicePlatform platform;
  final String osVersion;
  final String deviceName;
  final List<String> supportedAbis;
  final bool hasTouchscreen;
}
