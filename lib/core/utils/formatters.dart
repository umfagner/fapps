import 'package:intl/intl.dart';

String formatBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  double value = bytes.toDouble();
  int unitIndex = 0;
  while (value >= 1024 && unitIndex < units.length - 1) {
    value /= 1024;
    unitIndex++;
  }
  final decimals = unitIndex == 0 ? 0 : (value >= 100 ? 0 : 1);
  return '${value.toStringAsFixed(decimals)} ${units[unitIndex]}';
}

String formatSpeed(double bytesPerSecond) {
  if (bytesPerSecond <= 0) return '0 KB/s';
  if (bytesPerSecond < 1024 * 1024) {
    return '${(bytesPerSecond / 1024).toStringAsFixed(0)} KB/s';
  }
  return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';
}

String formatEta(int? seconds) {
  if (seconds == null || seconds <= 0) return 'Calculando...';
  if (seconds < 60) return '${seconds}s restantes';
  final minutes = seconds ~/ 60;
  final remSeconds = seconds % 60;
  if (minutes < 60) {
    return remSeconds == 0 ? '${minutes}m restantes' : '${minutes}m ${remSeconds}s';
  }
  final hours = minutes ~/ 60;
  final remMinutes = minutes % 60;
  return '${hours}h ${remMinutes}m';
}

String formatDatePtBr(String isoDate) {
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;
  return DateFormat('dd/MM/yyyy').format(parsed.toLocal());
}

String formatDateTimePtBr(DateTime? dateTime) {
  if (dateTime == null) return 'Nunca sincronizado';
  return DateFormat("dd/MM/yyyy 'às' HH:mm").format(dateTime.toLocal());
}

String shortSha256(String hash) {
  final clean = hash.trim().toLowerCase();
  if (clean.length <= 16) return clean;
  return '${clean.substring(0, 8)}...${clean.substring(clean.length - 8)}';
}
