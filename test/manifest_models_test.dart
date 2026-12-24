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
    expect(manifest.selfApp!.latestVersionForPlatform(DevicePlatform.windows)?.version, '1.1.0');
    expect(manifest.selfApp!.latestVersionForPlatform(DevicePlatform.androidTv)?.version, '1.1.0');

    // Windows lista FontasPro (excluindo a própria central)
    final windowsApps = manifest.appsForPlatform(DevicePlatform.windows);
    expect(windowsApps.map((a) => a.id).toList(), ['fontaspro']);

    // Android Mobile lista os 4 apps reais do Drive
    final mobileApps = manifest.appsForPlatform(DevicePlatform.androidMobile);
    expect(mobileApps.map((a) => a.id).toList(), ['fanuerflix', 'fifras', 'fiinances', 'freino']);

    // Android TV lista apenas o FanuerFlix e resolve o pacote dedicado de TV
    final tvApps = manifest.appsForPlatform(DevicePlatform.androidTv);
    expect(tvApps.map((a) => a.id).toList(), ['fanuerflix']);

    final fanuerFlix = tvApps.first;
    expect(fanuerFlix.identifiers.androidPackageFor(DevicePlatform.androidMobile), 'com.streamflix.iptv');
    expect(fanuerFlix.identifiers.androidPackageFor(DevicePlatform.androidTv), 'com.streamflix.iptv.tv');

    // Histórico Mobile tem v1.4.0 e v1.0.0 para rollback; TV tem v1.4.0
    final mobileVersions = fanuerFlix.versionsForPlatform(DevicePlatform.androidMobile);
    expect(mobileVersions.map((v) => v.version).toList(), ['1.4.0', '1.0.0']);
    final tvVersions = fanuerFlix.versionsForPlatform(DevicePlatform.androidTv);
    expect(tvVersions.map((v) => v.version).toList(), ['1.4.0']);
  });

  test('rejects unsupported schemaVersion', () {
    expect(
      () => AppManifest.fromJson(const {'schemaVersion': 99, 'apps': []}),
      throwsA(isA<ManifestValidationException>()),
    );
  });
}
