import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/manifest_models.dart';
import 'settings_repository.dart';

class ManifestLoadResult {
  const ManifestLoadResult({
    required this.manifest,
    required this.source,
    required this.loadedAt,
    this.warningMessage,
  });

  final AppManifest manifest;
  final ManifestSource source;
  final DateTime loadedAt;
  final String? warningMessage;
}

class ManifestRepository {
  ManifestRepository({
    required SettingsRepository settingsRepository,
    http.Client? httpClient,
    Future<String> Function(String assetPath)? assetLoader,
  })  : _settings = settingsRepository,
        _client = httpClient ?? http.Client(),
        _assetLoader = assetLoader ?? rootBundle.loadString;

  final SettingsRepository _settings;
  final http.Client _client;
  final Future<String> Function(String assetPath) _assetLoader;

  AppManifest parseManifestJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const ManifestValidationException(
        'O arquivo manifest.json deve conter um objeto JSON na raiz.',
      );
    }
    return AppManifest.fromJson(decoded);
  }

  Future<ManifestLoadResult> loadManifest({
    required String url,
    required bool useDemoManifest,
    bool forceRemote = false,
  }) async {
    final now = DateTime.now();

    if (useDemoManifest && !forceRemote) {
      final demoJson = await _assetLoader(AppConstants.demoManifestAsset);
      final manifest = parseManifestJson(demoJson);
      return ManifestLoadResult(
        manifest: manifest,
        source: ManifestSource.demo,
        loadedAt: now,
      );
    }

    final uri = Uri.tryParse(url.trim());
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http') || uri.host.isEmpty) {
      return _fallback(
        reason: 'URL do manifesto inválida. Usando fonte alternativa.',
        now: now,
      );
    }

    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Cache-Control': 'no-cache',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return await _fallback(
          reason: 'Servidor retornou HTTP ${response.statusCode} ao buscar o manifesto.',
          now: now,
        );
      }

      final body = utf8.decode(response.bodyBytes);
      final manifest = parseManifestJson(body);
      await _settings.saveManifestCache(body, now);

      return ManifestLoadResult(
        manifest: manifest,
        source: ManifestSource.remote,
        loadedAt: now,
      );
    } on FormatException catch (e) {
      return _fallback(
        reason: 'JSON do manifesto remoto inválido: ${e.message}',
        now: now,
      );
    } on ManifestValidationException catch (e) {
      return _fallback(
        reason: e.message,
        now: now,
      );
    } catch (e) {
      return _fallback(
        reason: 'Não foi possível conectar ao manifesto remoto ($e).',
        now: now,
      );
    }
  }

  Future<ManifestLoadResult> _fallback({
    required String reason,
    required DateTime now,
  }) async {
    final snapshot = await _settings.load();
    final cached = snapshot.cachedManifestJson;
    if (cached != null && cached.isNotEmpty) {
      try {
        final manifest = parseManifestJson(cached);
        return ManifestLoadResult(
          manifest: manifest,
          source: ManifestSource.cache,
          loadedAt: snapshot.lastSync ?? now,
          warningMessage: '$reason Exibindo cache local.',
        );
      } catch (_) {
        // Cache corrompido: segue para o manifesto de demonstração.
      }
    }

    final demoJson = await _assetLoader(AppConstants.demoManifestAsset);
    final manifest = parseManifestJson(demoJson);
    return ManifestLoadResult(
      manifest: manifest,
      source: ManifestSource.demo,
      loadedAt: now,
      warningMessage: '$reason Exibindo manifesto de demonstração.',
    );
  }
}
