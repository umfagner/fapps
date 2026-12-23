import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class SettingsSnapshot {
  const SettingsSnapshot({
    required this.manifestUrl,
    required this.useDemoManifest,
    required this.silentInstallWindows,
    required this.lastSync,
    required this.cachedManifestJson,
  });

  final String manifestUrl;
  final bool useDemoManifest;
  final bool silentInstallWindows;
  final DateTime? lastSync;
  final String? cachedManifestJson;
}

class SettingsRepository {
  SettingsRepository({this._prefs});

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SettingsSnapshot> load() async {
    final prefs = await _instance();
    final url = prefs.getString(AppConstants.prefManifestUrl) ?? AppConstants.defaultManifestUrl;
    final useDemo = prefs.getBool(AppConstants.prefUseDemoManifest) ?? false;
    final silentWin = prefs.getBool(AppConstants.prefSilentInstallWindows) ?? true;
    final lastSyncRaw = prefs.getString(AppConstants.prefLastSyncIso);
    final cachedJson = prefs.getString(AppConstants.prefCachedManifestJson);

    return SettingsSnapshot(
      manifestUrl: url,
      useDemoManifest: useDemo,
      silentInstallWindows: silentWin,
      lastSync: lastSyncRaw != null ? DateTime.tryParse(lastSyncRaw) : null,
      cachedManifestJson: cachedJson,
    );
  }

  Future<void> setManifestUrl(String url) async {
    final prefs = await _instance();
    await prefs.setString(AppConstants.prefManifestUrl, url.trim());
  }

  Future<void> setUseDemoManifest(bool value) async {
    final prefs = await _instance();
    await prefs.setBool(AppConstants.prefUseDemoManifest, value);
  }

  Future<void> setSilentInstallWindows(bool value) async {
    final prefs = await _instance();
    await prefs.setBool(AppConstants.prefSilentInstallWindows, value);
  }

  Future<void> saveManifestCache(String rawJson, DateTime syncTime) async {
    final prefs = await _instance();
    await prefs.setString(AppConstants.prefCachedManifestJson, rawJson);
    await prefs.setString(AppConstants.prefLastSyncIso, syncTime.toIso8601String());
  }
}
