import 'package:material_ui/material_ui.dart';

import 'fapps_tokens.dart';
import 'fapps_typography.dart';

@immutable
class FappsColorsExtension extends ThemeExtension<FappsColorsExtension> {
  const FappsColorsExtension({
    required this.sidebarBackground,
    required this.cardSurface,
    required this.elevatedSurface,
    required this.subtleSurface,
    required this.borderSubtle,
    required this.borderStrong,
    required this.focusColor,
    required this.focusGlow,
    required this.accentHover,
    required this.accentPressed,
    required this.accentMuted,
    required this.statusUpToDate,
    required this.statusUpToDateBg,
    required this.statusWarning,
    required this.statusWarningBg,
    required this.statusError,
    required this.statusErrorBg,
    required this.textMuted,
  });

  final Color sidebarBackground;
  final Color cardSurface;
  final Color elevatedSurface;
  final Color subtleSurface;
  final Color borderSubtle;
  final Color borderStrong;
  final Color focusColor;
  final Color focusGlow;
  final Color accentHover;
  final Color accentPressed;
  final Color accentMuted;
  final Color statusUpToDate;
  final Color statusUpToDateBg;
  final Color statusWarning;
  final Color statusWarningBg;
  final Color statusError;
  final Color statusErrorBg;
  final Color textMuted;

  static const FappsColorsExtension brand = FappsColorsExtension(
    sidebarBackground: FappsColors.surfaceSidebar,
    cardSurface: FappsColors.surfaceCard,
    elevatedSurface: FappsColors.surfaceElevated,
    subtleSurface: FappsColors.surfaceSubtle,
    borderSubtle: FappsColors.borderSubtle,
    borderStrong: FappsColors.borderStrong,
    focusColor: FappsColors.sophisticatedRed,
    focusGlow: FappsColors.sophisticatedRedGlow,
    accentHover: FappsColors.sophisticatedRedHover,
    accentPressed: FappsColors.sophisticatedRedPressed,
    accentMuted: FappsColors.sophisticatedRedMuted,
    statusUpToDate: FappsColors.statusUpToDate,
    statusUpToDateBg: FappsColors.statusUpToDateBg,
    statusWarning: FappsColors.statusWarning,
    statusWarningBg: FappsColors.statusWarningBg,
    statusError: FappsColors.statusError,
    statusErrorBg: FappsColors.statusErrorBg,
    textMuted: FappsColors.textMuted,
  );

  @override
  FappsColorsExtension copyWith({
    Color? sidebarBackground,
    Color? cardSurface,
    Color? elevatedSurface,
    Color? subtleSurface,
    Color? borderSubtle,
    Color? borderStrong,
    Color? focusColor,
    Color? focusGlow,
    Color? accentHover,
    Color? accentPressed,
    Color? accentMuted,
    Color? statusUpToDate,
    Color? statusUpToDateBg,
    Color? statusWarning,
    Color? statusWarningBg,
    Color? statusError,
    Color? statusErrorBg,
    Color? textMuted,
  }) {
    return FappsColorsExtension(
      sidebarBackground: sidebarBackground ?? this.sidebarBackground,
      cardSurface: cardSurface ?? this.cardSurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      focusColor: focusColor ?? this.focusColor,
      focusGlow: focusGlow ?? this.focusGlow,
      accentHover: accentHover ?? this.accentHover,
      accentPressed: accentPressed ?? this.accentPressed,
      accentMuted: accentMuted ?? this.accentMuted,
      statusUpToDate: statusUpToDate ?? this.statusUpToDate,
      statusUpToDateBg: statusUpToDateBg ?? this.statusUpToDateBg,
      statusWarning: statusWarning ?? this.statusWarning,
      statusWarningBg: statusWarningBg ?? this.statusWarningBg,
      statusError: statusError ?? this.statusError,
      statusErrorBg: statusErrorBg ?? this.statusErrorBg,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  FappsColorsExtension lerp(ThemeExtension<FappsColorsExtension>? other, double t) {
    if (other is! FappsColorsExtension) return this;
    return FappsColorsExtension(
      sidebarBackground: Color.lerp(sidebarBackground, other.sidebarBackground, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      focusColor: Color.lerp(focusColor, other.focusColor, t)!,
      focusGlow: Color.lerp(focusGlow, other.focusGlow, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentPressed: Color.lerp(accentPressed, other.accentPressed, t)!,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t)!,
      statusUpToDate: Color.lerp(statusUpToDate, other.statusUpToDate, t)!,
      statusUpToDateBg: Color.lerp(statusUpToDateBg, other.statusUpToDateBg, t)!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      statusWarningBg: Color.lerp(statusWarningBg, other.statusWarningBg, t)!,
      statusError: Color.lerp(statusError, other.statusError, t)!,
      statusErrorBg: Color.lerp(statusErrorBg, other.statusErrorBg, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

extension FappsThemeContext on BuildContext {
  FappsColorsExtension get fapps =>
      Theme.of(this).extension<FappsColorsExtension>() ?? FappsColorsExtension.brand;
}

abstract final class FappsTheme {
  static ThemeData dark({bool isTv = false}) {
    final textTheme = FappsTypography.buildTextTheme(isTv: isTv);
    final colorScheme = const ColorScheme.dark(
      primary: FappsColors.sophisticatedRed,
      onPrimary: FappsColors.pureWhite,
      primaryContainer: FappsColors.sophisticatedRedMuted,
      onPrimaryContainer: FappsColors.pureWhite,
      secondary: FappsColors.pureWhite,
      onSecondary: FappsColors.deepBlack,
      secondaryContainer: FappsColors.surfaceElevated,
      onSecondaryContainer: FappsColors.pureWhite,
      surface: FappsColors.darkCharcoal,
      onSurface: FappsColors.pureWhite,
      onSurfaceVariant: FappsColors.textSecondary,
      surfaceContainerLowest: FappsColors.deepBlack,
      surfaceContainerLow: FappsColors.surfaceSidebar,
      surfaceContainer: FappsColors.darkCharcoal,
      surfaceContainerHigh: FappsColors.surfaceElevated,
      surfaceContainerHighest: FappsColors.surfaceSubtle,
      outline: FappsColors.borderStrong,
      outlineVariant: FappsColors.borderSubtle,
      error: FappsColors.statusError,
      onError: FappsColors.pureWhite,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: FappsColors.deepBlack,
      canvasColor: FappsColors.deepBlack,
      fontFamily: FappsTypography.uiFamily,
      textTheme: textTheme,
      extensions: const [FappsColorsExtension.brand],
      splashFactory: InkSparkle.splashFactory,
      highlightColor: FappsColors.sophisticatedRed.withValues(alpha: 0.12),
      hoverColor: FappsColors.pureWhite.withValues(alpha: 0.05),
      focusColor: FappsColors.sophisticatedRed.withValues(alpha: 0.24),
      dividerTheme: const DividerThemeData(
        color: FappsColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: FappsColors.textSecondary,
        size: 20,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: FappsColors.deepBlack,
        foregroundColor: FappsColors.pureWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: FappsColors.darkCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: FappsRadii.brMd,
          side: const BorderSide(color: FappsColors.borderSubtle),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: FappsColors.darkCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: FappsRadii.brLg,
          side: const BorderSide(color: FappsColors.borderStrong),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: FappsColors.borderSubtle,
        indicatorColor: FappsColors.sophisticatedRed,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: FappsColors.pureWhite,
        unselectedLabelColor: FappsColors.textMuted,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return FappsColors.surfaceSubtle;
            }
            if (states.contains(WidgetState.pressed)) {
              return FappsColors.sophisticatedRedPressed;
            }
            if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
              return FappsColors.sophisticatedRedHover;
            }
            return FappsColors.sophisticatedRed;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return FappsColors.textDisabled;
            return FappsColors.pureWhite;
          }),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: isTv ? 26 : 20,
              vertical: isTv ? 16 : 13,
            ),
          ),
          shape: WidgetStateProperty.resolveWith((states) {
            final focused = states.contains(WidgetState.focused);
            return RoundedRectangleBorder(
              borderRadius: FappsRadii.brSm,
              side: focused
                  ? const BorderSide(color: FappsColors.pureWhite, width: 2)
                  : BorderSide.none,
            );
          }),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return FappsColors.textDisabled;
            return FappsColors.pureWhite;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
              return FappsColors.surfaceElevated;
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(color: FappsColors.sophisticatedRed, width: 2);
            }
            if (states.contains(WidgetState.hovered)) {
              return const BorderSide(color: FappsColors.pureWhite, width: 1);
            }
            return const BorderSide(color: FappsColors.borderStrong, width: 1);
          }),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: isTv ? 22 : 16,
              vertical: isTv ? 14 : 11,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: FappsRadii.brSm),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return FappsColors.textDisabled;
            if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
              return FappsColors.pureWhite;
            }
            return FappsColors.textSecondary;
          }),
          overlayColor: WidgetStatePropertyAll(
            FappsColors.sophisticatedRed.withValues(alpha: 0.14),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: FappsRadii.brSm),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FappsColors.surfaceSidebar,
        hintStyle: textTheme.bodyMedium?.copyWith(color: FappsColors.textMuted),
        labelStyle: textTheme.labelMedium,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: FappsRadii.brSm,
          borderSide: const BorderSide(color: FappsColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: FappsRadii.brSm,
          borderSide: const BorderSide(color: FappsColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: FappsRadii.brSm,
          borderSide: const BorderSide(color: FappsColors.sophisticatedRed, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: FappsRadii.brSm,
          borderSide: const BorderSide(color: FappsColors.statusError),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: FappsRadii.brSm,
          borderSide: const BorderSide(color: FappsColors.statusError, width: 1.6),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return FappsColors.pureWhite;
          return FappsColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return FappsColors.sophisticatedRed;
          return FappsColors.surfaceSubtle;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) return FappsColors.pureWhite;
          return FappsColors.borderStrong;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FappsColors.sophisticatedRed,
        linearTrackColor: FappsColors.surfaceSubtle,
        circularTrackColor: FappsColors.surfaceSubtle,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FappsColors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: FappsColors.pureWhite),
        actionTextColor: FappsColors.sophisticatedRedHover,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: FappsRadii.brSm,
          side: const BorderSide(color: FappsColors.borderStrong),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FappsColors.surfaceSidebar,
        indicatorColor: FappsColors.sophisticatedRed.withValues(alpha: 0.18),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontSize: 11.5,
            color: selected ? FappsColors.pureWhite : FappsColors.textMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? FappsColors.sophisticatedRed : FappsColors.textMuted,
            size: 22,
          );
        }),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(FappsColors.borderStrong),
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(6),
      ),
    );
  }
}
