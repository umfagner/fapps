import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/download_task.dart';
import '../../domain/models/installed_app_info.dart';
import 'fapps_focusable.dart';

/// Botão principal dinâmico (Instalar / Atualizar / Abrir) com telemetria de download e SHA-256.
class AppActionButton extends StatelessWidget {
  const AppActionButton({
    super.key,
    required this.status,
    required this.downloadState,
    required this.onInstall,
    required this.onUpdate,
    required this.onOpen,
    required this.onCancel,
    this.isTv = false,
    this.expand = false,
    this.autofocus = false,
  });

  final AppInstallStatus status;
  final DownloadTaskState? downloadState;
  final VoidCallback onInstall;
  final VoidCallback onUpdate;
  final VoidCallback onOpen;
  final VoidCallback onCancel;
  final bool isTv;
  final bool expand;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final task = downloadState;
    if (task != null && task.isActive) {
      return _ActiveProgressPanel(
        task: task,
        onCancel: onCancel,
        isTv: isTv,
      );
    }

    final String label;
    final IconData icon;
    final VoidCallback action;
    final Color bgColor;
    final Color fgColor;

    switch (status) {
      case AppInstallStatus.notInstalled:
        label = 'Instalar';
        icon = Icons.download_rounded;
        action = onInstall;
        bgColor = FappsColors.sophisticatedRed;
        fgColor = FappsColors.pureWhite;
      case AppInstallStatus.updateAvailable:
        label = 'Atualizar';
        icon = Icons.system_update_alt_rounded;
        action = onUpdate;
        bgColor = FappsColors.sophisticatedRed;
        fgColor = FappsColors.pureWhite;
      case AppInstallStatus.upToDate:
      case AppInstallStatus.newerInstalled:
        label = 'Abrir';
        icon = Icons.open_in_new_rounded;
        action = onOpen;
        bgColor = FappsColors.pureWhite;
        fgColor = FappsColors.deepBlack;
    }

    final button = FappsFocusable(
      autofocus: autofocus,
      isTv: isTv,
      onPressed: action,
      borderRadius: FappsRadii.brSm,
      backgroundColor: bgColor,
      focusedBackgroundColor: status == AppInstallStatus.upToDate || status == AppInstallStatus.newerInstalled
          ? FappsColors.pureWhite
          : FappsColors.sophisticatedRedHover,
      borderColor: Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: isTv ? 30 : 24,
        vertical: isTv ? 15 : 13,
      ),
      semanticLabel: label,
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: isTv ? 22 : 19, color: fgColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: FappsTypography.uiFamily,
              fontSize: isTv ? 16 : 14.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: fgColor,
            ),
          ),
        ],
      ),
    );

    if (expand) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class _ActiveProgressPanel extends StatelessWidget {
  const _ActiveProgressPanel({
    required this.task,
    required this.onCancel,
    required this.isTv,
  });

  final DownloadTaskState task;
  final VoidCallback onCancel;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final progress = task.progress;
    final percentText = progress != null ? '${(progress * 100).round()}%' : '--%';

    String phaseLabel;
    IconData phaseIcon;
    switch (task.phase) {
      case DownloadPhase.verifying:
        phaseLabel = 'Validando SHA-256...';
        phaseIcon = Icons.verified_user_rounded;
      case DownloadPhase.installing:
        phaseLabel = 'Iniciando instalador...';
        phaseIcon = Icons.install_desktop_rounded;
      default:
        phaseLabel = 'Baixando v${task.version}';
        phaseIcon = Icons.downloading_rounded;
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 420),
      padding: const EdgeInsets.all(FappsSpacing.sm),
      decoration: BoxDecoration(
        color: FappsColors.surfaceSidebar,
        borderRadius: FappsRadii.brMd,
        border: Border.all(color: FappsColors.sophisticatedRed.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(phaseIcon, size: 16, color: FappsColors.sophisticatedRed),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  phaseLabel,
                  style: const TextStyle(
                    fontFamily: FappsTypography.uiFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: FappsColors.pureWhite,
                  ),
                ),
              ),
              Text(
                percentText,
                style: FappsTypography.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: FappsColors.pureWhite,
                ),
              ),
              if (task.phase == DownloadPhase.downloading) ...[
                const SizedBox(width: 8),
                FappsFocusable(
                  isTv: isTv,
                  onPressed: onCancel,
                  borderRadius: FappsRadii.brPill,
                  padding: const EdgeInsets.all(4),
                  semanticLabel: 'Cancelar download',
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: FappsColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: FappsRadii.brPill,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: FappsColors.surfaceSubtle,
              valueColor: const AlwaysStoppedAnimation<Color>(FappsColors.sophisticatedRed),
            ),
          ),
          if (task.phase == DownloadPhase.downloading) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '${formatBytes(task.downloadedBytes)} / ${task.totalBytes > 0 ? formatBytes(task.totalBytes) : '--'}',
                  style: FappsTypography.mono(size: 10.5, color: FappsColors.textMuted),
                ),
                const Spacer(),
                Text(
                  '${formatSpeed(task.speedBytesPerSecond)} • ${formatEta(task.etaSeconds)}',
                  style: FappsTypography.mono(size: 10.5, color: FappsColors.textSecondary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
