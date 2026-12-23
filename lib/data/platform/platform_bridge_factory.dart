import 'dart:io';

import 'android_platform_bridge.dart';
import 'fallback_platform_bridge.dart';
import 'platform_bridge.dart';
import 'windows_platform_bridge.dart';

PlatformBridge createPlatformBridge() {
  if (Platform.isAndroid) {
    return AndroidPlatformBridge();
  }
  if (Platform.isWindows) {
    return WindowsPlatformBridge();
  }
  return FallbackPlatformBridge();
}
