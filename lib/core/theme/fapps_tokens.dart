import 'package:material_ui/material_ui.dart';

/// Tokens oficiais do Kit da Marca FAPPS.
/// Fonte única de verdade para cores, superfícies, estados e espaçamentos.
abstract final class FappsColors {
  // Paleta oficial do Kit da Marca
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color deepBlack = Color(0xFF0A0A0A);
  static const Color darkCharcoal = Color(0xFF141414);
  static const Color sophisticatedRed = Color(0xFFE50914);

  // Estados de interação do accent vermelho
  static const Color sophisticatedRedHover = Color(0xFFF6121D);
  static const Color sophisticatedRedPressed = Color(0xFFB80710);
  static const Color sophisticatedRedMuted = Color(0xFF4A0D11);
  static const Color sophisticatedRedGlow = Color(0x66E50914);

  // Escala de superfícies escuras harmonizadas com #0A0A0A e #141414
  static const Color surfaceBase = deepBlack;
  static const Color surfaceSidebar = Color(0xFF0E0E0E);
  static const Color surfaceCard = darkCharcoal;
  static const Color surfaceElevated = Color(0xFF1C1C1F);
  static const Color surfaceSubtle = Color(0xFF232327);
  static const Color surfaceOverlay = Color(0xE60A0A0A);

  // Bordas e divisórias
  static const Color borderSubtle = Color(0xFF242428);
  static const Color borderStrong = Color(0xFF38383E);
  static const Color borderFocus = sophisticatedRed;

  // Tipografia e contrastes
  static const Color textPrimary = pureWhite;
  static const Color textSecondary = Color(0xFFC4C4CA);
  static const Color textMuted = Color(0xFF8A8A93);
  static const Color textDisabled = Color(0xFF5A5A62);

  // Estados semânticos discretos (alinhados à estética escura da marca)
  static const Color statusUpToDate = Color(0xFF22C55E);
  static const Color statusUpToDateBg = Color(0x1F22C55E);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusWarningBg = Color(0x1FF59E0B);
  static const Color statusInfo = Color(0xFFD4D4D8);
  static const Color statusInfoBg = Color(0x1AD4D4D8);
  static const Color statusError = Color(0xFFFF4D58);
  static const Color statusErrorBg = Color(0x26E50914);
}

abstract final class FappsSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

abstract final class FappsRadii {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static BorderRadius get brXs => BorderRadius.circular(xs);
  static BorderRadius get brSm => BorderRadius.circular(sm);
  static BorderRadius get brMd => BorderRadius.circular(md);
  static BorderRadius get brLg => BorderRadius.circular(lg);
  static BorderRadius get brXl => BorderRadius.circular(xl);
  static BorderRadius get brPill => BorderRadius.circular(pill);
}

abstract final class FappsDurations {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 360);
  static const Duration splashMin = Duration(milliseconds: 1100);
}
