import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/download_task.dart';
import '../../domain/models/manifest_models.dart';

class _ActiveDownloadToken {
  bool cancelled = false;
  http.Client? client;
}

class DownloadService {
  DownloadService({
    Future<Directory> Function()? cacheDirectoryProvider,
    http.Client Function()? clientFactory,
  })  : _cacheDirectoryProvider = cacheDirectoryProvider ?? getTemporaryDirectory,
        _clientFactory = clientFactory ?? http.Client.new;

  final Future<Directory> Function() _cacheDirectoryProvider;
  final http.Client Function() _clientFactory;
  final Map<String, _ActiveDownloadToken> _activeTokens = {};

  Future<Directory> _downloadDir() async {
    final base = await _cacheDirectoryProvider();
    final dir = Directory(p.join(base.path, AppConstants.downloadSubfolder));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _safeFileName(String raw) {
    return raw.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  }

  Future<String> computeFileSha256(File file) async {
    final output = _SingleDigestSink();
    final input = sha256.startChunkedConversion(output);
    await for (final chunk in file.openRead()) {
      input.add(chunk);
    }
    input.close();
    return output.value.toString().toLowerCase();
  }

  Future<File?> findCachedVerifiedFile({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
  }) async {
    final dir = await _downloadDir();
    final safeName = _safeFileName('${app.id}_${version.version}_${artifact.fileName}');
    final finalFile = File(p.join(dir.path, safeName));
    if (!finalFile.existsSync()) return null;

    final expected = artifact.sha256.trim().toLowerCase();
    if (expected.isEmpty) return finalFile;

    final actual = await computeFileSha256(finalFile);
    if (actual == expected) return finalFile;

    try {
      await finalFile.delete();
    } catch (_) {}
    return null;
  }

  void cancel(String appId) {
    final token = _activeTokens[appId];
    if (token != null) {
      token.cancelled = true;
      token.client?.close();
    }
  }

  Future<int> getCacheSizeBytes() async {
    final dir = await _downloadDir();
    if (!dir.existsSync()) return 0;
    int total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  Future<void> clearCache() async {
    final dir = await _downloadDir();
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }

  Future<DownloadTaskState> downloadAndVerify({
    required ManagedApp app,
    required AppVersion version,
    required PlatformArtifact artifact,
    required void Function(DownloadTaskState state) onProgress,
  }) async {
    // Reaproveita pacote já baixado e íntegro (útil após desinstalar para downgrade no Android).
    final cached = await findCachedVerifiedFile(
      app: app,
      version: version,
      artifact: artifact,
    );
    if (cached != null) {
      final length = await cached.length();
      final ready = DownloadTaskState(
        appId: app.id,
        version: version.version,
        phase: DownloadPhase.readyToInstall,
        downloadedBytes: length,
        totalBytes: length,
        filePath: cached.path,
        computedSha256: artifact.sha256.trim().toLowerCase(),
      );
      onProgress(ready);
      return ready;
    }

    cancel(app.id);
    final token = _ActiveDownloadToken();
    final client = _clientFactory();
    token.client = client;
    _activeTokens[app.id] = token;

    final dir = await _downloadDir();
    final safeName = _safeFileName('${app.id}_${version.version}_${artifact.fileName}');
    final finalFile = File(p.join(dir.path, safeName));
    final partFile = File('${finalFile.path}.part');

    var state = DownloadTaskState(
      appId: app.id,
      version: version.version,
      phase: DownloadPhase.downloading,
      totalBytes: artifact.sizeBytes,
    );
    onProgress(state);

    IOSink? sink;
    try {
      final uri = Uri.tryParse(artifact.url);
      if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
        throw const FormatException('URL de download inválida.');
      }

      final request = http.Request('GET', uri);
      final response = await client.send(request).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Servidor retornou HTTP ${response.statusCode} ao baixar o pacote.');
      }

      final totalBytes = response.contentLength ?? artifact.sizeBytes;
      state = state.copyWith(totalBytes: totalBytes);

      if (partFile.existsSync()) {
        await partFile.delete();
      }
      sink = partFile.openWrite();

      final digestSink = _SingleDigestSink();
      final hashInput = sha256.startChunkedConversion(digestSink);

      final stopwatch = Stopwatch()..start();
      final samples = Queue<({int ms, int bytes})>();
      samples.add((ms: 0, bytes: 0));
      int downloaded = 0;
      int lastEmitMs = -100;

      await for (final chunk in response.stream) {
        if (token.cancelled) {
          throw _DownloadCancelledException();
        }

        sink.add(chunk);
        hashInput.add(chunk);
        downloaded += chunk.length;

        final nowMs = stopwatch.elapsedMilliseconds;
        samples.add((ms: nowMs, bytes: downloaded));
        while (samples.length > 2 && nowMs - samples.first.ms > 2000) {
          samples.removeFirst();
        }

        if (nowMs - lastEmitMs >= 100 || (totalBytes > 0 && downloaded >= totalBytes)) {
          lastEmitMs = nowMs;
          final dtMs = nowMs - samples.first.ms;
          final db = downloaded - samples.first.bytes;
          final speed = dtMs > 0 ? (db / (dtMs / 1000.0)) : 0.0;
          final remaining = totalBytes > downloaded ? totalBytes - downloaded : 0;
          final eta = (speed > 0 && totalBytes > 0) ? (remaining / speed).ceil() : null;

          state = state.copyWith(
            phase: DownloadPhase.downloading,
            downloadedBytes: downloaded,
            totalBytes: totalBytes,
            speedBytesPerSecond: speed,
            etaSeconds: eta,
          );
          onProgress(state);
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (token.cancelled) {
        throw _DownloadCancelledException();
      }

      state = state.copyWith(
        phase: DownloadPhase.verifying,
        downloadedBytes: downloaded,
        totalBytes: totalBytes > 0 ? totalBytes : downloaded,
        speedBytesPerSecond: 0,
        etaSeconds: 0,
      );
      onProgress(state);

      hashInput.close();
      final actualSha = digestSink.value.toString().toLowerCase();
      final expectedSha = artifact.sha256.trim().toLowerCase();

      if (expectedSha.isNotEmpty && actualSha != expectedSha) {
        if (partFile.existsSync()) {
          await partFile.delete();
        }
        final failed = state.copyWith(
          phase: DownloadPhase.error,
          computedSha256: actualSha,
          errorMessage:
              'Falha na validação SHA-256. Esperado ${expectedSha.substring(0, expectedSha.length.clamp(0, 12))}..., recebido ${actualSha.substring(0, 12)}...',
        );
        onProgress(failed);
        return failed;
      }

      if (finalFile.existsSync()) {
        await finalFile.delete();
      }
      await partFile.rename(finalFile.path);

      final ready = state.copyWith(
        phase: DownloadPhase.readyToInstall,
        filePath: finalFile.path,
        computedSha256: actualSha,
        clearError: true,
      );
      onProgress(ready);
      return ready;
    } on _DownloadCancelledException {
      await _cleanupFile(sink, partFile);
      final cancelled = state.copyWith(
        phase: DownloadPhase.cancelled,
        speedBytesPerSecond: 0,
        errorMessage: 'Download cancelado.',
      );
      onProgress(cancelled);
      return cancelled;
    } catch (e) {
      await _cleanupFile(sink, partFile);
      if (token.cancelled) {
        final cancelled = state.copyWith(
          phase: DownloadPhase.cancelled,
          speedBytesPerSecond: 0,
          errorMessage: 'Download cancelado.',
        );
        onProgress(cancelled);
        return cancelled;
      }
      final failed = state.copyWith(
        phase: DownloadPhase.error,
        speedBytesPerSecond: 0,
        errorMessage: 'Erro no download: $e',
      );
      onProgress(failed);
      return failed;
    } finally {
      client.close();
      if (identical(_activeTokens[app.id], token)) {
        _activeTokens.remove(app.id);
      }
    }
  }

  Future<void> _cleanupFile(IOSink? sink, File partFile) async {
    try {
      await sink?.close();
    } catch (_) {}
    try {
      if (partFile.existsSync()) {
        await partFile.delete();
      }
    } catch (_) {}
  }
}

class _DownloadCancelledException implements Exception {}

class _SingleDigestSink implements Sink<Digest> {
  Digest? _value;

  Digest get value {
    final result = _value;
    if (result == null) {
      throw StateError('SHA-256 digest ainda não foi calculado.');
    }
    return result;
  }

  @override
  void add(Digest data) {
    _value = data;
  }

  @override
  void close() {}
}
