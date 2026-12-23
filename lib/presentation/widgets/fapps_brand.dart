import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';

/// Fundo atmosférico oficial FAPPS: Deep Black (#0A0A0A) com sutil aura vermelha (#E50914) nos cantos.
class FappsAmbientBackground extends StatelessWidget {
  const FappsAmbientBackground({
    super.key,
    required this.child,
    this.intensity = 1.0,
  });

  final Widget child;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FappsColors.deepBlack,
        gradient: RadialGradient(
          center: const Alignment(0.88, -0.78),
          radius: 1.05,
          colors: [
            FappsColors.sophisticatedRed.withValues(alpha: 0.16 * intensity),
            FappsColors.deepBlack.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.92, 0.92),
            radius: 0.95,
            colors: [
              FappsColors.sophisticatedRed.withValues(alpha: 0.11 * intensity),
              FappsColors.deepBlack.withValues(alpha: 0.0),
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Ícone squircle oficial FAPPS usando o asset de alta resolução do Kit da Marca.
class FappsAppIcon extends StatelessWidget {
  const FappsAppIcon({
    super.key,
    this.size = 44,
    this.glow = false,
  });

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: FappsColors.sophisticatedRed.withValues(alpha: 0.34),
                  blurRadius: size * 0.42,
                  spreadRadius: size * 0.02,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Image.asset(
          AppConstants.brandIconAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _FappsRibbonFallback(size: size),
        ),
      ),
    );
  }
}

/// Monograma circular oficial FAPPS com anel de atualização vermelho (#E50914).
class FappsMonogram extends StatelessWidget {
  const FappsMonogram({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: FappsColors.darkCharcoal,
              border: Border.all(
                color: FappsColors.pureWhite.withValues(alpha: 0.72),
                width: 1.4,
              ),
            ),
            padding: EdgeInsets.all(size * 0.16),
            child: Image.asset(
              AppConstants.brandSymbolAsset,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => CustomPaint(
                painter: _RibbonFPainter(),
              ),
            ),
          ),
          Positioned(
            right: -size * 0.04,
            bottom: -size * 0.04,
            child: Container(
              width: size * 0.42,
              height: size * 0.42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FappsColors.sophisticatedRed,
                border: Border.all(color: FappsColors.deepBlack, width: 1.8),
              ),
              child: Icon(
                Icons.sync_rounded,
                color: FappsColors.pureWhite,
                size: size * 0.26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wordmark tipográfico oficial FAPPS.
class FappsWordmark extends StatelessWidget {
  const FappsWordmark({
    super.key,
    this.fontSize = 30,
    this.showSubtitle = false,
  });

  final double fontSize;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.appName,
          style: FappsTypography.wordmark(size: fontSize),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            AppConstants.appSubtitleEn,
            style: FappsTypography.mono(
              size: (fontSize * 0.28).clamp(8.5, 11.5),
              weight: FontWeight.w600,
              color: FappsColors.textMuted,
              letterSpacing: 1.6,
            ),
          ),
        ],
      ],
    );
  }
}

/// Emblema em pílula "FAPPS ✓ UPDATE HUB" do Kit da Marca.
class FappsUpdateHubPill extends StatelessWidget {
  const FappsUpdateHubPill({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: FappsColors.darkCharcoal,
        borderRadius: FappsRadii.brPill,
        border: Border.all(color: FappsColors.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppConstants.appName,
            style: FappsTypography.wordmark(size: compact ? 15 : 17),
          ),
          const SizedBox(width: 6),
          Container(
            width: compact ? 16 : 18,
            height: compact ? 16 : 18,
            decoration: const BoxDecoration(
              color: FappsColors.sophisticatedRed,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              size: compact ? 11 : 12,
              color: FappsColors.pureWhite,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'UPDATE HUB',
            style: FappsTypography.mono(
              size: compact ? 9 : 10,
              weight: FontWeight.w600,
              color: FappsColors.textSecondary,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}

class _FappsRibbonFallback extends StatelessWidget {
  const _FappsRibbonFallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: FappsColors.darkCharcoal,
      padding: EdgeInsets.all(size * 0.2),
      child: CustomPaint(painter: _RibbonFPainter()),
    );
  }
}

class _RibbonFPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final redPaint = Paint()..color = FappsColors.sophisticatedRed;
    final whitePaint = Paint()..color = FappsColors.pureWhite;

    final redTop = Path()
      ..moveTo(w * 0.24, h * 0.28)
      ..quadraticBezierTo(w * 0.55, h * 0.14, w * 0.86, h * 0.12)
      ..quadraticBezierTo(w * 0.72, h * 0.30, w * 0.24, h * 0.36)
      ..close();
    canvas.drawPath(redTop, redPaint);

    final redMid = Path()
      ..moveTo(w * 0.24, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.45, w * 0.74, h * 0.43)
      ..quadraticBezierTo(w * 0.60, h * 0.60, w * 0.24, h * 0.64)
      ..close();
    canvas.drawPath(redMid, redPaint);

    final upper = Path()
      ..moveTo(w * 0.20, h * 0.54)
      ..quadraticBezierTo(w * 0.20, h * 0.16, w * 0.42, h * 0.10)
      ..lineTo(w * 0.88, h * 0.08)
      ..quadraticBezierTo(w * 0.76, h * 0.28, w * 0.44, h * 0.28)
      ..quadraticBezierTo(w * 0.38, h * 0.30, w * 0.38, h * 0.44)
      ..close();
    canvas.drawPath(upper, whitePaint);

    final lower = Path()
      ..moveTo(w * 0.20, h * 0.90)
      ..lineTo(w * 0.20, h * 0.58)
      ..quadraticBezierTo(w * 0.24, h * 0.40, w * 0.46, h * 0.39)
      ..lineTo(w * 0.74, h * 0.39)
      ..quadraticBezierTo(w * 0.66, h * 0.56, w * 0.44, h * 0.56)
      ..lineTo(w * 0.38, h * 0.58)
      ..lineTo(w * 0.38, h * 0.80)
      ..quadraticBezierTo(w * 0.38, h * 0.92, w * 0.20, h * 0.90)
      ..close();
    canvas.drawPath(lower, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
