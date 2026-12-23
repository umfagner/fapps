import 'package:material_ui/material_ui.dart';

import 'fapps_tokens.dart';

/// Hierarquia tipográfica oficial da marca FAPPS:
/// - BarlowCondensed: wordmark, títulos de destaque e KPIs
/// - Inter: títulos de UI, nomes de aplicativos, botões, corpo e changelogs
/// - JetBrainsMono: versões, hashes SHA-256, velocidade de download e URLs
abstract final class FappsTypography {
  static const String displayFamily = 'BarlowCondensed';
  static const String uiFamily = 'Inter';
  static const String monoFamily = 'JetBrainsMono';

  static TextStyle wordmark({double size = 34, Color color = FappsColors.pureWhite}) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.4,
      height: 0.95,
      color: color,
    );
  }

  static TextStyle kpi({double size = 44, Color color = FappsColors.pureWhite}) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
      height: 1.0,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w500,
    Color color = FappsColors.textSecondary,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextTheme buildTextTheme({required bool isTv}) {
    final double s = isTv ? 1.12 : 1.0;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFamily,
        fontSize: 48 * s,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        height: 1.0,
        color: FappsColors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFamily,
        fontSize: 36 * s,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
        height: 1.05,
        color: FappsColors.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: displayFamily,
        fontSize: 28 * s,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        height: 1.1,
        color: FappsColors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: displayFamily,
        fontSize: 26 * s,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.15,
        color: FappsColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: uiFamily,
        fontSize: 22 * s,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.2,
        color: FappsColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: uiFamily,
        fontSize: 18 * s,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.25,
        color: FappsColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFamily,
        fontSize: 17 * s,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: FappsColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFamily,
        fontSize: 15 * s,
        fontWeight: FontWeight.w600,
        color: FappsColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFamily,
        fontSize: 13 * s,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: FappsColors.textSecondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFamily,
        fontSize: 15 * s,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: FappsColors.textSecondary,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFamily,
        fontSize: 13.5 * s,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: FappsColors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFamily,
        fontSize: 12 * s,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: FappsColors.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFamily,
        fontSize: 14 * s,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: FappsColors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFamily,
        fontSize: 11.5 * s,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: FappsColors.textSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: monoFamily,
        fontSize: 10.5 * s,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: FappsColors.textMuted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
