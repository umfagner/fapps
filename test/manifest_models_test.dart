import 'dart:convert';
import 'dart:io';

import 'package:fapps/domain/models/device_platform.dart';
import 'package:fapps/domain/models/manifest_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses root manifest.json and filters apps by platform', () async {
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

    // Windows e Android Mobile devem listar CineStream Pro e SyncVault (excluindo self)
    final windowsApps = manifest.appsForPlatform(DevicePlatform.windows);
    expect(windowsApps.map((a) => a.id).toList(), ['cinestream-pro', 'syncvault']);

    final mobileApps = manifest.appsForPlatform(DevicePlatform.androidMobile);
    expect(mobileApps.map((a) => a.id).toList(), ['cinestream-pro', 'syncvault']);

    // Android TV deve filtrar SyncVault fora automaticamente
    final tvApps = manifest.appsForPlatform(DevicePlatform.androidTv);
    expect(tvApps.map((a) => a.id).toList(), ['cinestream-pro']);

    // Versões ordenadas da mais recente para a mais antiga
    final cine = tvApps.first;
    final tvVersions = cine.versionsForPlatform(DevicePlatform.androidTv);
    expect(tvVersions.map((v) => v.version).toList(), ['3.2.0', '3.1.4', '3.0.0']);
  });

  test('rejects unsupported schemaVersion', () {
    expect(
      () => AppManifest.fromJson(const {'schemaVersion': 99, 'apps': []}),
      throwsA(isA<ManifestValidationException>()),
    );
  });
}
