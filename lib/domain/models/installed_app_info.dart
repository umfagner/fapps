import 'package:flutter/foundation.dart';

enum AppInstallStatus {
  notInstalled,
  updateAvailable,
  upToDate,
  newerInstalled;

  String get label {
    switch (this) {
      case AppInstallStatus.notInstalled:
        return 'Não instalado';
      case AppInstallStatus.updateAvailable:
        return 'Atualização disponível';
      case AppInstallStatus.upToDate:
        return 'Atualizado';
      case AppInstallStatus.newerInstalled:
        return 'Versão mais nova';
    }
  }
}

enum VersionActionType {
  install,
  upgrade,
  current,
  downgrade,
}

@immutable
class InstalledAppInfo {
  const InstalledAppInfo({
    required this.isInstalled,
    this.versionName,
    this.versionCode,
    this.installPath,
    this.executablePath,
    this.uninstallCommand,
    this.detectionSource = 'none',
  });

  static const InstalledAppInfo notInstalled = InstalledAppInfo(isInstalled: false);

  final bool isInstalled;
  final String? versionName;
  final int? versionCode;
  final String? installPath;
  final String? executablePath;
  final String? uninstallCommand;
  final String detectionSource;

  String get displayVersion {
    if (!isInstalled) return 'Não instalado';
    if (versionName == null || versionName!.isEmpty) return 'Instalado';
    return 'v$versionName';
  }
}
