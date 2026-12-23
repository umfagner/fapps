import 'package:flutter/foundation.dart';

enum DownloadPhase {
  idle,
  downloading,
  verifying,
  readyToInstall,
  installing,
  completed,
  error,
  cancelled,
}

@immutable
class DownloadTaskState {
  const DownloadTaskState({
    required this.appId,
    required this.version,
    this.phase = DownloadPhase.idle,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.speedBytesPerSecond = 0,
    this.etaSeconds,
    this.filePath,
    this.errorMessage,
    this.computedSha256,
  });

  final String appId;
  final String version;
  final DownloadPhase phase;
  final int downloadedBytes;
  final int totalBytes;
  final double speedBytesPerSecond;
  final int? etaSeconds;
  final String? filePath;
  final String? errorMessage;
  final String? computedSha256;

  bool get isActive =>
      phase == DownloadPhase.downloading ||
      phase == DownloadPhase.verifying ||
      phase == DownloadPhase.installing;

  double? get progress {
    if (phase == DownloadPhase.verifying ||
        phase == DownloadPhase.readyToInstall ||
        phase == DownloadPhase.completed) {
      return 1.0;
    }
    if (totalBytes <= 0) return null;
    return (downloadedBytes / totalBytes).clamp(0.0, 1.0);
  }

  DownloadTaskState copyWith({
    DownloadPhase? phase,
    int? downloadedBytes,
    int? totalBytes,
    double? speedBytesPerSecond,
    int? etaSeconds,
    String? filePath,
    String? errorMessage,
    String? computedSha256,
    bool clearError = false,
  }) {
    return DownloadTaskState(
      appId: appId,
      version: version,
      phase: phase ?? this.phase,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      speedBytesPerSecond: speedBytesPerSecond ?? this.speedBytesPerSecond,
      etaSeconds: etaSeconds ?? this.etaSeconds,
      filePath: filePath ?? this.filePath,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      computedSha256: computedSha256 ?? this.computedSha256,
    );
  }
}
