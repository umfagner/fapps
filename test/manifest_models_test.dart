import 'dart:convert';
import 'dart:io';

import 'package:fapps/domain/models/device_platform.dart';
import 'package:fapps/domain/models/manifest_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses root manifest.json with real user apps and filters by platform', () async {
    final file = File('manifest.json');
    expect(file.existsSync(), isTrue);

    final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final manifest = AppManifest.fromJson(raw);

    expect(manifest.schemaVersion, 1);
    expect(manifest.hubName, 'FAPPS');
    expect(manifest.selfApp, isNotNull);
    expect(manifest.selfApp!.id, 'fapps-hub');
    expect(manifest.selfApp!.latestVersionForPlatform(DevicePlatform.windows)?.version, '1.3.0');
    expect(manifest.selfApp!.latestVersionForPlatform(DevicePlatform.androidTv)?.version, '1.3.0');

    // Windows lista FanuerFlix (.zip portátil), Fexto (.exe NSIS), Fideo (.exe Inno Setup), Fifras (.zip portátil), FontasPJ (.exe NSIS) e FontasPro (.exe NSIS)
    final windowsApps = manifest.appsForPlatform(DevicePlatform.windows);
    expect(windowsApps.map((a) => a.id).toList(), ['fanuerflix', 'fexto', 'fideo', 'fifras', 'fontaspj', 'fontaspro']);

    // Android Mobile lista os 8 apps reais publicados no catálogo
    final mobileApps = manifest.appsForPlatform(DevicePlatform.androidMobile);
    expect(mobileApps.map((a) => a.id).toList(), ['fanuerflix', 'fanuerflix-lite', 'fexto', 'fideo', 'fifras', 'fiinances', 'fontaspj', 'freino']);

    // Android TV lista FanuerFlix e FanuerFlix Lite com seus pacotes dedicados de TV
    final tvApps = manifest.appsForPlatform(DevicePlatform.androidTv);
    expect(tvApps.map((a) => a.id).toList(), ['fanuerflix', 'fanuerflix-lite']);

    final fanuerFlix = tvApps.first;
    expect(fanuerFlix.identifiers.androidPackageFor(DevicePlatform.androidMobile), 'com.streamflix.iptv');
    expect(fanuerFlix.identifiers.androidPackageFor(DevicePlatform.androidTv), 'com.streamflix.iptv.tv');

    final fanuerFlixLite = tvApps.last;
    expect(fanuerFlixLite.identifiers.androidPackageFor(DevicePlatform.androidMobile), 'com.streamflix.iptv.lite');
    expect(fanuerFlixLite.identifiers.androidPackageFor(DevicePlatform.androidTv), 'com.streamflix.iptv.tv.lite');
    expect(fanuerFlixLite.versionsForPlatform(DevicePlatform.androidMobile).map((v) => v.version).toList(), ['1.0.4', '1.0.3', '1.0.2', '1.0.1', '1.0.0']);
    expect(fanuerFlixLite.versionsForPlatform(DevicePlatform.androidTv).map((v) => v.version).toList(), ['1.0.4', '1.0.3', '1.0.2', '1.0.1', '1.0.0']);

    final fontasPj = windowsApps.firstWhere((a) => a.id == 'fontaspj');
    expect(fontasPj.versionsForPlatform(DevicePlatform.windows).map((v) => v.version).toList(), ['1.3.1', '1.3.0', '1.2.1', '1.2.0', '1.1.0', '1.0.1', '1.0.0']);
    expect(fontasPj.versionsForPlatform(DevicePlatform.androidMobile).map((v) => v.version).toList(), ['1.3.1', '1.3.0', '1.2.1', '1.2.0', '1.1.0', '1.0.1', '1.0.0']);

    final fideo = mobileApps.firstWhere((a) => a.id == 'fideo');
    expect(fideo.versionsForPlatform(DevicePlatform.androidMobile).map((v) => v.version).toList(), ['1.4.2', '1.4.1', '1.4.0', '1.0.0']);
    expect(fideo.versionsForPlatform(DevicePlatform.windows).map((v) => v.version).toList(), ['1.4.2']);

    // Histórico: Mobile (1.8.0, 1.7.0, 1.6.7..1.0.0), TV (1.8.0..1.4.0), Windows (1.8.0, 1.7.0, 1.6.5..1.4.1)
    final mobileVersions = fanuerFlix.versionsForPlatform(DevicePlatform.androidMobile);
    expect(mobileVersions.map((v) => v.version).toList(), ['1.8.0', '1.7.0', '1.6.7', '1.6.6', '1.6.5', '1.6.4', '1.6.3', '1.6.2', '1.6.1', '1.6.0', '1.5.0', '1.4.3', '1.4.2', '1.4.1', '1.4.0', '1.0.0']);
    final tvVersions = fanuerFlix.versionsForPlatform(DevicePlatform.androidTv);
    expect(tvVersions.map((v) => v.version).toList(), ['1.8.0', '1.7.0', '1.6.9', '1.6.8', '1.6.7', '1.6.6', '1.6.5', '1.6.4', '1.6.3', '1.6.2', '1.6.1', '1.6.0', '1.5.0', '1.4.3', '1.4.2', '1.4.1', '1.4.0']);
    final winVersions = fanuerFlix.versionsForPlatform(DevicePlatform.windows);
    expect(winVersions.map((v) => v.version).toList(), ['1.8.0', '1.7.0', '1.6.5', '1.6.4', '1.6.3', '1.6.2', '1.6.1', '1.6.0', '1.5.0', '1.4.3', '1.4.2', '1.4.1']);
  });

  test('all apps in manifest.json include rich details, previews, highlights, tags, and specs', () async {
    final file = File('manifest.json');
    final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final manifest = AppManifest.fromJson(raw);

    expect(manifest.apps.length, 10);
    for (final app in manifest.apps) {
      expect(app.effectiveDescription, isNotEmpty, reason: '${app.id} description');
      expect(app.bannerUrl, isNotNull, reason: '${app.id} bannerUrl');
      expect(app.bannerUrl, isNotEmpty, reason: '${app.id} bannerUrl empty');
      expect(app.screenshots.length, greaterThanOrEqualTo(2), reason: '${app.id} screenshots');
      expect(app.highlights.length, greaterThanOrEqualTo(4), reason: '${app.id} highlights');
      expect(app.tags, isNotEmpty, reason: '${app.id} tags');
      expect(app.specs, isNotEmpty, reason: '${app.id} specs');
    }
  });

  test('parses AppScreenshot/AppHighlight and prioritizes screenshots for current platform', () {
    final app = ManagedApp.fromJson(const {
      'id': 'sample',
      'name': 'Sample',
      'platforms': ['windows', 'android_tv'],
      'screenshots': [
        {
          'url': 'https://example.com/win.jpg',
          'title': 'Win',
          'caption': 'Desktop view',
          'platform': 'WINDOWS',
          'orientation': 'landscape',
          'isIllustrative': true,
        },
        {
          'url': 'https://example.com/all.jpg',
          'title': 'All',
        },
        {
          'url': 'https://example.com/tv.jpg',
          'title': 'TV',
          'platform': 'android_tv',
          'orientation': 'portrait',
        },
        {
          'url': '   ',
          'title': 'Ignored Empty URL',
        },
      ],
      'highlights': [
        {'title': 'Fast', 'description': 'Quick sync', 'icon': 'SPEED'},
        {'title': '', 'description': 'Ignored empty title'},
      ],
    });

    expect(app.screenshots.length, 3);
    expect(app.highlights.length, 1);
    expect(app.highlights.first.icon, 'speed');

    final tvOrder = app.screenshotsForPlatform(DevicePlatform.androidTv);
    expect(tvOrder.map((s) => s.title).toList(), ['TV', 'All', 'Win']);
    expect(tvOrder.first.isPortrait, isTrue);
    expect(tvOrder.last.isIllustrative, isTrue);
  });

  test('rejects unsupported schemaVersion', () {
    expect(
      () => AppManifest.fromJson(const {'schemaVersion': 99, 'apps': []}),
      throwsA(isA<ManifestValidationException>()),
    );
  });
}
