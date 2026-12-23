import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../domain/models/installed_app_info.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.borderColor,
    this.icon,
    this.mono = false,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color? borderColor;
  final IconData? icon;
  final bool mono;

  factory StatusBadge.forInstallStatus(AppInstallStatus status) {
    switch (status) {
      case AppInstallStatus.updateAvailable:
        return const StatusBadge(
          label: 'ATUALIZAÇÃO',
          foreground: FappsColors.pureWhite,
          background: FappsColors.sophisticatedRed,
          icon: Icons.arrow_upward_rounded,
        );
      case AppInstallStatus.upToDate:
        return StatusBadge(
          label: 'ATUALIZADO',
          foreground: FappsColors.statusUpToDate,
          background: FappsColors.statusUpToDateBg,
          borderColor: FappsColors.statusUpToDate.withValues(alpha: 0.4),
          icon: Icons.check_circle_rounded,
        );
      case AppInstallStatus.newerInstalled:
        return StatusBadge(
          label: 'MAIS RECENTE',
          foreground: FappsColors.statusWarning,
          background: FappsColors.statusWarningBg,
          borderColor: FappsColors.statusWarning.withValues(alpha: 0.4),
          icon: Icons.verified_rounded,
        );
      case AppInstallStatus.notInstalled:
        return const StatusBadge(
          label: 'DISPONÍVEL',
          foreground: FappsColors.textSecondary,
          background: FappsColors.surfaceSubtle,
          borderColor: FappsColors.borderStrong,
          icon: Icons.download_rounded,
        );
    }
  }

  factory StatusBadge.platform(String label) {
    return StatusBadge(
      label: label,
      foreground: FappsColors.pureWhite,
      background: FappsColors.surfaceElevated,
      borderColor: FappsColors.borderStrong,
      mono: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: FappsRadii.brPill,
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: mono
                ? FappsTypography.mono(
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: foreground,
                    letterSpacing: 0.6,
                  )
                : TextStyle(
                    fontFamily: FappsTypography.uiFamily,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: foreground,
                  ),
          ),
        ],
      ),
    );
  }
}
