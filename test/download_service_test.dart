import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fapps/data/services/download_service.dart';
import 'package:fapps/domain/models/download_task.dart';
import 'package:fapps/domain/models/manifest_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late Directory tempDir;
  late List<int> payload;
  late String validSha256;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('fapps_dl_test_');
    payload = List<int>.generate(128 * 1024, (i) => i % 251);
    validSha256 = sha256.convert(payload).toString().toLowerCase();

    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      if (req.uri.path == '/ok.apk') {
        req.response.statusCode = HttpStatus.ok;
        req.response.contentLength = payload.length;
        const chunkSize = 16 * 1024;
        for (var i = 0; i < payload.length; i += chunkSize) {
          final end = (i + chunkSize).clamp(0, payload.length);
          req.response.add(payload.sublist(i, end));
        }
        await req.response.close();
      } else {
        req.response.statusCode = HttpStatus.notFound;
        await req.response.close();
      }
    });
  });

  tearDown(() async {
    await server.close(force: true);
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  ManagedApp buildApp() => const ManagedApp(
        id: 'test-app',
        name: 'Test App',
        tagline: 'Tag',
        description: 'Desc',
        category: 'Sistema',
        developer: 'FAPPS',
        isSelf: false,
        accentColorHex: '#E50914',
        platforms: ['android'],
        identifiers: AppIdentifiers(androidPackage: 'com.fapps.test'),
        versions: [],
      );

  test('downloads, reports progress, verifies SHA-256, and reuses verified cache', () async {
    final service = DownloadService(cacheDirectoryProvider: () async => tempDir);
    final url = 'http://127.0.0.1:${server.port}/ok.apk';
    final artifact = PlatformArtifact(
      url: url,
      sha256: validSha256,
      sizeBytes: payload.length,
      installerType: InstallerType.apk,
    );
    final version = AppVersion(
      version: '1.0.0',
      versionCode: 100,
      releaseDate: '2026-12-20',
      channel: 'stable',
      changelog: const [],
      artifacts: {'android': artifact},
    );

    final phases = <DownloadPhase>[];
    final result = await service.downloadAndVerify(
      app: buildApp(),
      version: version,
      artifact: artifact,
      onProgress: (state) => phases.add(state.phase),
    );

    expect(result.phase, DownloadPhase.readyToInstall);
    expect(result.computedSha256, validSha256);
    expect(result.filePath, isNotNull);
    expect(File(result.filePath!).existsSync(), isTrue);
    expect(phases, contains(DownloadPhase.downloading));
    expect(phases, contains(DownloadPhase.verifying));
    expect(phases.last, DownloadPhase.readyToInstall);

    // Segunda chamada deve reaproveitar o cache já verificado
    final cached = await service.findCachedVerifiedFile(
      app: buildApp(),
      version: version,
      artifact: artifact,
    );
    expect(cached?.path, result.filePath);
  });

  test('rejects corrupted package when SHA-256 does not match and deletes temp file', () async {
    final service = DownloadService(cacheDirectoryProvider: () async => tempDir);
    final url = 'http://127.0.0.1:${server.port}/ok.apk';
    final artifact = PlatformArtifact(
      url: url,
      sha256: '0' * 64,
      sizeBytes: payload.length,
      installerType: InstallerType.apk,
    );
    final version = AppVersion(
      version: '1.0.1',
      versionCode: 101,
      releaseDate: '2026-12-21',
      channel: 'stable',
      changelog: const [],
      artifacts: {'android': artifact},
    );

    final result = await service.downloadAndVerify(
      app: buildApp(),
      version: version,
      artifact: artifact,
      onProgress: (_) {},
    );

    expect(result.phase, DownloadPhase.error);
    expect(result.errorMessage, contains('SHA-256'));
    expect(await service.getCacheSizeBytes(), 0);
  });
}
