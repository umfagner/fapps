import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../widgets/fapps_brand.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  late final Animation<double> _scale = Tween<double>(begin: 0.92, end: 1.0).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FappsColors.deepBlack,
      body: FappsAmbientBackground(
        intensity: 1.15,
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: ScaleTransition(
              scale: _scale,
              child: Padding(
                padding: const EdgeInsets.all(FappsSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FappsAppIcon(size: 112, glow: true),
                    const SizedBox(height: FappsSpacing.xl),
                    Text(
                      AppConstants.appName,
                      style: FappsTypography.wordmark(size: 52),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 44,
                      height: 3,
                      decoration: BoxDecoration(
                        color: FappsColors.sophisticatedRed,
                        borderRadius: FappsRadii.brPill,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppConstants.appTagline.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: FappsTypography.mono(
                        size: 11,
                        weight: FontWeight.w600,
                        color: FappsColors.textSecondary,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: 180,
                      child: ClipRRect(
                        borderRadius: FappsRadii.brPill,
                        child: const LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: FappsColors.surfaceElevated,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            FappsColors.sophisticatedRed,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Sincronizando catálogo e verificando pacotes...',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
