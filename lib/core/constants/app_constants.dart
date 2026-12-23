abstract final class AppConstants {
  static const String appName = 'FAPPS';
  static const String appTagline = 'Central de Atualização de Aplicativos';
  static const String appSubtitleEn = 'APP UPDATE HUB';
  static const String appFooter = 'Sua central de atualização de aplicativos';
  static const String platformChannel = 'com.fapps.hub/platform';

  static const String selfAppId = 'fapps-hub';
  static const String selfPackageName = 'com.fapps.hub';

  static const String demoManifestAsset = 'assets/demo/manifest.json';
  static const String brandIconAsset = 'assets/brand/fapps_icon.png';
  static const String brandSymbolAsset = 'assets/brand/fapps_symbol.png';
  static const String brandTvBannerAsset = 'assets/brand/fapps_tv_banner.png';

  static const String defaultManifestUrl =
      'https://raw.githubusercontent.com/seu-usuario/fapps-manifest/main/manifest.json';

  static const String prefManifestUrl = 'fapps.manifest_url';
  static const String prefUseDemoManifest = 'fapps.use_demo_manifest';
  static const String prefSilentInstallWindows = 'fapps.silent_install_windows';
  static const String prefLastSyncIso = 'fapps.last_sync_iso';
  static const String prefCachedManifestJson = 'fapps.cached_manifest_json';

  static const String downloadSubfolder = 'fapps_downloads';
  static const String windowsRegistryAppsRoot = r'SOFTWARE\FAPPS\Apps';
  static const String windowsInstalledStoreFile = 'installed_apps.json';
}
