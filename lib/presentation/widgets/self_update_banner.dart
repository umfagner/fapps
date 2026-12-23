import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../domain/models/download_task.dart';
import '../../domain/models/manifest_models.dart';
import 'fapps_brand.dart';
import 'fapps_focusable.dart';

/// Banner de auto-atualização da própria Central FAPPS.
class SelfUpdateBanner extends StatelessWidget {
  const SelfUpdateBanner({
    super.key,
    required this.currentVersion,
    required this.latestVersion,
    required this.downloadState,
    required this.onUpdateNow,
    this.isTv = false,
  });

  final String currentVersion;
  final AppVersion latestVersion;
  final DownloadTaskState? downloadState;
  final VoidCallback onUpdateNow;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final busy = downloadState?.isActive == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: FappsColors.darkCharcoal,
        borderRadius: FappsRadii.brMd,
        border: Border.all(
          color: FappsColors.sophisticatedRed.withValues(alpha: 0.72),
          width: 1.2,
        ),
        gradient: LinearGradient(
          colors: [
            FappsColors.sophisticatedRed.withValues(alpha: 0.18),
            FappsColors.darkCharcoal,
          ],
        ),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FappsMonogram(size: 36),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nova versão da Central FAPPS disponível',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: FappsColors.pureWhite,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v$currentVersion → v${latestVersion.version} • Auto-atualização verificada por SHA-256',
                      style: FappsTypography.mono(
                        size: 11,
                        color: FappsColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          FappsFocusable(
            isTv: isTv,
            onPressed: busy ? null : onUpdateNow,
            borderRadius: FappsRadii.brSm,
            backgroundColor: FappsColors.sophisticatedRed,
            focusedBackgroundColor: FappsColors.sophisticatedRedHover,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            semanticLabel: 'Atualizar FAPPS agora',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: FappsColors.pureWhite,
                    ),
                  )
                else
                  const Icon(
                    Icons.upgrade_rounded,
                    size: 17,
                    color: FappsColors.pureWhite,
                  ),
                const SizedBox(width: 6),
                Text(
                  busy ? 'Atualizando...' : 'Atualizar Central',
                  style: const TextStyle(
                    fontFamily: FappsTypography.uiFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: FappsColors.pureWhite,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
