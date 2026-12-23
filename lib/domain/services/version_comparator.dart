import '../models/installed_app_info.dart';
import '../models/manifest_models.dart';

class _ParsedSemVer {
  const _ParsedSemVer({
    required this.parts,
    this.preRelease,
  });

  final List<int> parts;
  final String? preRelease;

  static _ParsedSemVer parse(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
    final dashIdx = cleaned.indexOf('-');
    final core = dashIdx >= 0 ? cleaned.substring(0, dashIdx) : cleaned;
    final pre = dashIdx >= 0 ? cleaned.substring(dashIdx + 1) : null;

    final parts = core
        .split('.')
        .map((segment) => int.tryParse(segment.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();

    while (parts.length < 3) {
      parts.add(0);
    }

    return _ParsedSemVer(parts: parts, preRelease: pre);
  }

  int compareTo(_ParsedSemVer other) {
    final maxLen = parts.length > other.parts.length ? parts.length : other.parts.length;
    for (var i = 0; i < maxLen; i++) {
      final a = i < parts.length ? parts[i] : 0;
      final b = i < other.parts.length ? other.parts[i] : 0;
      if (a != b) return a.compareTo(b);
    }

    // Estável > pré-lançamento
    if (preRelease == null && other.preRelease != null) return 1;
    if (preRelease != null && other.preRelease == null) return -1;
    if (preRelease != null && other.preRelease != null) {
      return preRelease!.compareTo(other.preRelease!);
    }
    return 0;
  }
}

/// Compara duas versões usando `versionCode` quando ambos > 0; caso contrário compara SemVer.
/// Retorna negativo se A < B, 0 se iguais, positivo se A > B.
int compareVersions(
  String versionA,
  int? versionCodeA,
  String versionB,
  int? versionCodeB,
) {
  if (versionCodeA != null &&
      versionCodeB != null &&
      versionCodeA > 0 &&
      versionCodeB > 0 &&
      versionCodeA != versionCodeB) {
    return versionCodeA.compareTo(versionCodeB);
  }
  return _ParsedSemVer.parse(versionA).compareTo(_ParsedSemVer.parse(versionB));
}

/// Comparador decrescente (mais recente primeiro).
int compareVersionsDesc(
  String versionA,
  int? versionCodeA,
  String versionB,
  int? versionCodeB,
) {
  return compareVersions(versionB, versionCodeB, versionA, versionCodeA);
}

AppInstallStatus resolveInstallStatus({
  required InstalledAppInfo installed,
  required AppVersion? latestVersion,
}) {
  if (!installed.isInstalled) return AppInstallStatus.notInstalled;
  if (latestVersion == null) return AppInstallStatus.upToDate;

  final cmp = compareVersions(
    installed.versionName ?? '0.0.0',
    installed.versionCode,
    latestVersion.version,
    latestVersion.versionCode,
  );

  if (cmp < 0) return AppInstallStatus.updateAvailable;
  if (cmp > 0) return AppInstallStatus.newerInstalled;
  return AppInstallStatus.upToDate;
}

VersionActionType resolveVersionAction({
  required InstalledAppInfo installed,
  required AppVersion targetVersion,
}) {
  if (!installed.isInstalled) return VersionActionType.install;

  final cmp = compareVersions(
    targetVersion.version,
    targetVersion.versionCode,
    installed.versionName ?? '0.0.0',
    installed.versionCode,
  );

  if (cmp == 0) return VersionActionType.current;
  if (cmp > 0) return VersionActionType.upgrade;
  return VersionActionType.downgrade;
}

bool isDowngrade({
  required InstalledAppInfo installed,
  required AppVersion targetVersion,
}) {
  return resolveVersionAction(
        installed: installed,
        targetVersion: targetVersion,
      ) ==
      VersionActionType.downgrade;
}
