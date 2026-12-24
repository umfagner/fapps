import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../domain/models/manifest_models.dart';
import 'fapps_brand.dart';

Color parseAppAccent(String hex) {
  final clean = hex.replaceAll('#', '').trim();
  if (clean.length == 6) {
    final value = int.tryParse('FF$clean', radix: 16);
    if (value != null) return Color(value);
  }
  return FappsColors.sophisticatedRed;
}

IconData _iconForApp(ManagedApp app) {
  final id = app.id.toLowerCase();
  if (id.contains('fanuer') || id.contains('cine') || id.contains('stream') || id.contains('media')) {
    return Icons.play_circle_filled_rounded;
  }
  if (id.contains('fiinance') || id.contains('mordida') || id.contains('finance')) {
    return Icons.account_balance_wallet_rounded;
  }
  if (id.contains('fifra') || id.contains('cifra') || id.contains('music')) {
    return Icons.music_note_rounded;
  }
  if (id.contains('freino') || id.contains('treino') || id.contains('fit')) {
    return Icons.fitness_center_rounded;
  }
  if (id.contains('vault') || id.contains('sync') || id.contains('backup')) {
    return Icons.shield_rounded;
  }
  switch (app.category.toLowerCase()) {
    case 'entretenimento':
      return Icons.movie_creation_rounded;
    case 'música':
      return Icons.music_note_rounded;
    case 'finanças':
      return Icons.account_balance_wallet_rounded;
    case 'saúde e fitness':
      return Icons.fitness_center_rounded;
    case 'produtividade':
      return Icons.work_rounded;
    case 'sistema':
      return Icons.apps_rounded;
    default:
      return Icons.grid_view_rounded;
  }
}

/// Ícone estilizado do aplicativo (usa `iconUrl` quando existir, com fallback embutido ou monograma FAPPS).
class AppArtworkIcon extends StatelessWidget {
  const AppArtworkIcon({
    super.key,
    required this.app,
    this.size = 48,
  });

  final ManagedApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (app.isSelf) {
      return FappsAppIcon(size: size);
    }

    final accent = parseAppAccent(app.accentColorHex);
    final radius = BorderRadius.circular(size * 0.24);
    final localAsset = switch (app.id) {
      'fanuerflix' => 'assets/catalog_icons/fanuerflix.png',
      'fifras' => 'assets/catalog_icons/fifras.png',
      _ => null,
    };

    if (app.iconUrl != null && app.iconUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.network(
          app.iconUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => localAsset != null
              ? Image.asset(
                  localAsset,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _fallback(accent, radius),
                )
              : _fallback(accent, radius),
        ),
      );
    }
    if (localAsset != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          localAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(accent, radius),
        ),
      );
    }
    return _fallback(accent, radius);
  }

  Widget _fallback(Color accent, BorderRadius radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.28),
            FappsColors.darkCharcoal,
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Center(
        child: Icon(
          _iconForApp(app),
          size: size * 0.52,
          color: FappsColors.pureWhite,
        ),
      ),
    );
  }
}

/// Banner/capa hero para a página do aplicativo na área principal.
class AppHeroBanner extends StatelessWidget {
  const AppHeroBanner({
    super.key,
    required this.app,
    required this.child,
  });

  final ManagedApp app;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final accent = parseAppAccent(app.accentColorHex);

    return ClipRRect(
      borderRadius: FappsRadii.brLg,
      child: Container(
        decoration: BoxDecoration(
          color: FappsColors.darkCharcoal,
          borderRadius: FappsRadii.brLg,
          border: Border.all(color: FappsColors.borderSubtle),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FappsColors.darkCharcoal,
              accent.withValues(alpha: 0.22),
              FappsColors.deepBlack,
            ],
            stops: const [0.0, 0.58, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Grafismo sutil de marca d'água no canto direito
            Positioned(
              right: -24,
              bottom: -24,
              child: IgnorePointer(
                child: Icon(
                  _iconForApp(app),
                  size: 190,
                  color: FappsColors.pureWhite.withValues(alpha: 0.04),
                ),
              ),
            ),
            // Barra fina vermelha/accent no topo
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      FappsColors.sophisticatedRed,
                      accent.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(FappsSpacing.xl),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tag compacta de versão no estilo técnico JetBrainsMono.
class VersionPill extends StatelessWidget {
  const VersionPill({
    super.key,
    required this.version,
    this.isHighlighted = false,
  });

  final String version;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isHighlighted
            ? FappsColors.sophisticatedRed.withValues(alpha: 0.16)
            : FappsColors.surfaceSubtle,
        borderRadius: FappsRadii.brXs,
        border: Border.all(
          color: isHighlighted
              ? FappsColors.sophisticatedRed.withValues(alpha: 0.55)
              : FappsColors.borderStrong,
        ),
      ),
      child: Text(
        version,
        style: FappsTypography.mono(
          size: 11.5,
          weight: FontWeight.w600,
          color: isHighlighted ? FappsColors.pureWhite : FappsColors.textSecondary,
        ),
      ),
    );
  }
}
