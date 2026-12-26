import 'package:flutter/foundation.dart';

import '../services/version_comparator.dart';
import 'device_platform.dart';

enum ManifestSource {
  remote,
  cache,
  demo;

  String get label {
    switch (this) {
      case ManifestSource.remote:
        return 'Remoto';
      case ManifestSource.cache:
        return 'Cache local';
      case ManifestSource.demo:
        return 'Demonstração';
    }
  }
}

class ManifestValidationException implements Exception {
  const ManifestValidationException(this.message);
  final String message;

  @override
  String toString() => 'ManifestValidationException: $message';
}

@immutable
class AppManifest {
  const AppManifest({
    required this.schemaVersion,
    required this.hubName,
    required this.updatedAt,
    required this.selfAppId,
    required this.apps,
  });

  final int schemaVersion;
  final String hubName;
  final String updatedAt;
  final String selfAppId;
  final List<ManagedApp> apps;

  ManagedApp? get selfApp {
    for (final app in apps) {
      if (app.isSelf || app.id == selfAppId) return app;
    }
    return null;
  }

  List<ManagedApp> appsForPlatform(
    DevicePlatform platform, {
    bool includeSelf = false,
  }) {
    return apps.where((app) {
      if (!includeSelf && (app.isSelf || app.id == selfAppId)) return false;
      return app.supportsPlatform(platform);
    }).toList(growable: false);
  }

  factory AppManifest.fromJson(Map<String, dynamic> json) {
    final schemaVersion = (json['schemaVersion'] as num?)?.toInt() ?? 0;
    if (schemaVersion != 1) {
      throw ManifestValidationException(
        'Versão de schema não suportada: $schemaVersion (esperado: 1).',
      );
    }

    final rawApps = json['apps'];
    if (rawApps is! List) {
      throw const ManifestValidationException(
        'O campo "apps" precisa ser uma lista válida.',
      );
    }

    final apps = rawApps
        .whereType<Map<String, dynamic>>()
        .map(ManagedApp.fromJson)
        .toList(growable: false);

    return AppManifest(
      schemaVersion: schemaVersion,
      hubName: (json['hubName'] as String?)?.trim().isNotEmpty == true
          ? (json['hubName'] as String).trim()
          : 'FAPPS',
      updatedAt: (json['updatedAt'] as String?) ?? '',
      selfAppId: (json['selfAppId'] as String?) ?? 'fapps-hub',
      apps: apps,
    );
  }
}

@immutable
class AppScreenshot {
  const AppScreenshot({
    required this.url,
    this.title = '',
    this.caption = '',
    this.platform,
    this.orientation = 'landscape',
    this.isIllustrative = false,
  });

  final String url;
  final String title;
  final String caption;
  final String? platform;
  final String orientation;
  final bool isIllustrative;

  bool get isPortrait => orientation.toLowerCase() == 'portrait';

  factory AppScreenshot.fromJson(Map<String, dynamic> json) {
    final rawPlatform = (json['platform'] as String?)?.trim().toLowerCase();
    final rawOrientation = (json['orientation'] as String?)?.trim().toLowerCase();
    return AppScreenshot(
      url: (json['url'] as String?)?.trim() ?? '',
      title: (json['title'] as String?)?.trim() ?? '',
      caption: (json['caption'] as String?)?.trim() ?? '',
      platform: (rawPlatform != null && rawPlatform.isNotEmpty) ? rawPlatform : null,
      orientation: (rawOrientation != null && rawOrientation.isNotEmpty)
          ? rawOrientation
          : 'landscape',
      isIllustrative: (json['isIllustrative'] as bool?) ?? false,
    );
  }
}

@immutable
class AppHighlight {
  const AppHighlight({
    required this.title,
    required this.description,
    this.icon = 'sparkles',
  });

  final String title;
  final String description;
  final String icon;

  factory AppHighlight.fromJson(Map<String, dynamic> json) {
    final rawIcon = (json['icon'] as String?)?.trim().toLowerCase();
    return AppHighlight(
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      icon: (rawIcon != null && rawIcon.isNotEmpty) ? rawIcon : 'sparkles',
    );
  }
}

@immutable
class ManagedApp {
  const ManagedApp({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.category,
    required this.developer,
    required this.isSelf,
    required this.accentColorHex,
    required this.platforms,
    required this.identifiers,
    required this.versions,
    this.longDescription = '',
    this.screenshots = const [],
    this.highlights = const [],
    this.tags = const [],
    this.specs = const {},
    this.iconUrl,
    this.bannerUrl,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final String longDescription;
  final String category;
  final String developer;
  final bool isSelf;
  final String accentColorHex;
  final List<String> platforms;
  final AppIdentifiers identifiers;
  final List<AppVersion> versions;
  final List<AppScreenshot> screenshots;
  final List<AppHighlight> highlights;
  final List<String> tags;
  final Map<String, String> specs;
  final String? iconUrl;
  final String? bannerUrl;

  String get effectiveDescription =>
      longDescription.isNotEmpty ? longDescription : description;

  String? get primaryPreviewUrl {
    if (bannerUrl != null && bannerUrl!.trim().isNotEmpty) {
      return bannerUrl!.trim();
    }
    if (screenshots.isNotEmpty) {
      return screenshots.first.url;
    }
    return null;
  }

  /// Ordena as prévias priorizando a plataforma atual, depois neutras e demais plataformas.
  List<AppScreenshot> screenshotsForPlatform(DevicePlatform platform) {
    if (screenshots.isEmpty) return const [];
    final key = platform.manifestPlatformKey;
    final matching = <AppScreenshot>[];
    final neutral = <AppScreenshot>[];
    final others = <AppScreenshot>[];
    for (final shot in screenshots) {
      if (shot.platform == key) {
        matching.add(shot);
      } else if (shot.platform == null) {
        neutral.add(shot);
      } else {
        others.add(shot);
      }
    }
    return List.unmodifiable([...matching, ...neutral, ...others]);
  }

  bool supportsPlatform(DevicePlatform platform) {
    final key = platform.manifestPlatformKey;
    final hasPlatformDeclared = platforms.contains(key);
    final hasArtifact = versions.any((v) => v.artifactForPlatform(platform) != null);
    return hasPlatformDeclared && hasArtifact;
  }

  /// Retorna todas as versões compatíveis com a plataforma, ordenadas da mais recente para a mais antiga.
  List<AppVersion> versionsForPlatform(DevicePlatform platform) {
    final compatible = versions
        .where((v) => v.artifactForPlatform(platform) != null)
        .toList();
    compatible.sort((a, b) => compareVersionsDesc(a.version, a.versionCode, b.version, b.versionCode));
    return List.unmodifiable(compatible);
  }

  AppVersion? latestVersionForPlatform(DevicePlatform platform) {
    final list = versionsForPlatform(platform);
    return list.isEmpty ? null : list.first;
  }

  factory ManagedApp.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim() ?? '';
    final name = (json['name'] as String?)?.trim() ?? '';
    if (id.isEmpty || name.isEmpty) {
      throw const ManifestValidationException(
        'Todo aplicativo no manifesto precisa ter "id" e "name".',
      );
    }

    final rawPlatforms = (json['platforms'] as List?)
            ?.whereType<String>()
            .map((e) => e.trim().toLowerCase())
            .toList(growable: false) ??
        const <String>[];

    final rawVersions = (json['versions'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(AppVersion.fromJson)
            .toList(growable: false) ??
        const <AppVersion>[];

    final rawScreenshots = (json['screenshots'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(AppScreenshot.fromJson)
            .where((s) => s.url.isNotEmpty)
            .toList(growable: false) ??
        const <AppScreenshot>[];

    final rawHighlights = (json['highlights'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(AppHighlight.fromJson)
            .where((h) => h.title.isNotEmpty)
            .toList(growable: false) ??
        const <AppHighlight>[];

    final rawTags = (json['tags'] as List?)
            ?.whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false) ??
        const <String>[];

    final specs = <String, String>{};
    final rawSpecs = json['specs'];
    if (rawSpecs is Map) {
      rawSpecs.forEach((key, value) {
        if (key is String && value != null) {
          final k = key.trim();
          final v = value.toString().trim();
          if (k.isNotEmpty && v.isNotEmpty) {
            specs[k] = v;
          }
        }
      });
    }

    return ManagedApp(
      id: id,
      name: name,
      tagline: (json['tagline'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      longDescription: (json['longDescription'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? 'Geral',
      developer: (json['developer'] as String?)?.trim() ?? 'FAPPS Studio',
      isSelf: (json['isSelf'] as bool?) ?? false,
      accentColorHex: (json['accentColor'] as String?) ?? '#E50914',
      platforms: rawPlatforms,
      identifiers: AppIdentifiers.fromJson(
        (json['identifiers'] as Map<String, dynamic>?) ?? const {},
      ),
      versions: rawVersions,
      screenshots: List.unmodifiable(rawScreenshots),
      highlights: List.unmodifiable(rawHighlights),
      tags: List.unmodifiable(rawTags),
      specs: Map.unmodifiable(specs),
      iconUrl: (json['iconUrl'] as String?)?.trim(),
      bannerUrl: (json['bannerUrl'] as String?)?.trim(),
    );
  }
}

@immutable
class AppIdentifiers {
  const AppIdentifiers({
    this.androidPackage,
    this.androidTvPackage,
    this.windowsRegistryKey,
    this.windowsDisplayName,
    this.windowsInstallDir,
    this.windowsExecutable,
    this.windowsVersionFile,
  });

  final String? androidPackage;
  final String? androidTvPackage;
  final String? windowsRegistryKey;
  final String? windowsDisplayName;
  final String? windowsInstallDir;
  final String? windowsExecutable;
  final String? windowsVersionFile;

  /// Retorna o `packageName` correto para a plataforma Android atual (TV pode ter pacote separado).
  String? androidPackageFor(DevicePlatform platform) {
    if (platform == DevicePlatform.androidTv &&
        androidTvPackage != null &&
        androidTvPackage!.isNotEmpty) {
      return androidTvPackage;
    }
    return androidPackage;
  }

  factory AppIdentifiers.fromJson(Map<String, dynamic> json) {
    return AppIdentifiers(
      androidPackage: (json['androidPackage'] as String?)?.trim(),
      androidTvPackage: (json['androidTvPackage'] as String?)?.trim(),
      windowsRegistryKey: (json['windowsRegistryKey'] as String?)?.trim(),
      windowsDisplayName: (json['windowsDisplayName'] as String?)?.trim(),
      windowsInstallDir: (json['windowsInstallDir'] as String?)?.trim(),
      windowsExecutable: (json['windowsExecutable'] as String?)?.trim(),
      windowsVersionFile: (json['windowsVersionFile'] as String?)?.trim(),
    );
  }
}

@immutable
class AppVersion {
  const AppVersion({
    required this.version,
    required this.versionCode,
    required this.releaseDate,
    required this.channel,
    required this.changelog,
    required this.artifacts,
  });

  final String version;
  final int versionCode;
  final String releaseDate;
  final String channel;
  final List<String> changelog;
  final Map<String, PlatformArtifact> artifacts;

  PlatformArtifact? artifactForPlatform(DevicePlatform platform) {
    return artifacts[platform.manifestPlatformKey];
  }

  bool get isLegacy => channel.toLowerCase() == 'legacy';

  factory AppVersion.fromJson(Map<String, dynamic> json) {
    final version = (json['version'] as String?)?.trim() ?? '';
    if (version.isEmpty) {
      throw const ManifestValidationException(
        'Cada entrada em "versions" precisa informar o campo "version".',
      );
    }

    final rawChangelog = json['changelog'];
    final changelog = <String>[];
    if (rawChangelog is List) {
      for (final item in rawChangelog) {
        if (item is String && item.trim().isNotEmpty) {
          changelog.add(item.trim());
        }
      }
    } else if (rawChangelog is String && rawChangelog.trim().isNotEmpty) {
      changelog.add(rawChangelog.trim());
    }

    final rawArtifacts = (json['artifacts'] as Map<String, dynamic>?) ?? const {};
    final artifacts = <String, PlatformArtifact>{};
    rawArtifacts.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        artifacts[key.trim().toLowerCase()] = PlatformArtifact.fromJson(value);
      }
    });

    return AppVersion(
      version: version,
      versionCode: (json['versionCode'] as num?)?.toInt() ?? 0,
      releaseDate: (json['releaseDate'] as String?) ?? '',
      channel: (json['channel'] as String?) ?? 'stable',
      changelog: List.unmodifiable(changelog),
      artifacts: Map.unmodifiable(artifacts),
    );
  }
}

enum InstallerType {
  exe,
  msi,
  zip,
  apk,
  unknown;

  String get badgeLabel {
    switch (this) {
      case InstallerType.exe:
        return '.EXE';
      case InstallerType.msi:
        return '.MSI';
      case InstallerType.zip:
        return '.ZIP';
      case InstallerType.apk:
        return '.APK';
      case InstallerType.unknown:
        return 'PACOTE';
    }
  }

  static InstallerType parse(String? raw, String url) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    switch (normalized) {
      case 'exe':
        return InstallerType.exe;
      case 'msi':
        return InstallerType.msi;
      case 'zip':
        return InstallerType.zip;
      case 'apk':
        return InstallerType.apk;
    }
    final lowerUrl = url.toLowerCase();
    if (lowerUrl.endsWith('.exe')) return InstallerType.exe;
    if (lowerUrl.endsWith('.msi')) return InstallerType.msi;
    if (lowerUrl.endsWith('.zip')) return InstallerType.zip;
    if (lowerUrl.endsWith('.apk')) return InstallerType.apk;
    return InstallerType.unknown;
  }
}

@immutable
class PlatformArtifact {
  const PlatformArtifact({
    required this.url,
    required this.sha256,
    required this.sizeBytes,
    required this.installerType,
    this.silentArgs = const [],
  });

  final String url;
  final String sha256;
  final int sizeBytes;
  final InstallerType installerType;
  final List<String> silentArgs;

  String get fileName {
    final uri = Uri.tryParse(url);
    final seg = uri?.pathSegments.isNotEmpty == true ? uri!.pathSegments.last : '';
    if (seg.isNotEmpty) return seg;
    return 'package${installerType == InstallerType.unknown ? '' : '.${installerType.name}'}';
  }

  factory PlatformArtifact.fromJson(Map<String, dynamic> json) {
    final url = (json['url'] as String?)?.trim() ?? '';
    final sha256 = (json['sha256'] as String?)?.trim().toLowerCase() ?? '';
    final sizeBytes = (json['sizeBytes'] as num?)?.toInt() ?? 0;
    final silentArgs = (json['silentArgs'] as List?)
            ?.whereType<String>()
            .toList(growable: false) ??
        const <String>[];

    return PlatformArtifact(
      url: url,
      sha256: sha256,
      sizeBytes: sizeBytes,
      installerType: InstallerType.parse(json['installerType'] as String?, url),
      silentArgs: List.unmodifiable(silentArgs),
    );
  }
}
