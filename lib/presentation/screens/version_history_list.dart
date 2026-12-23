import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/device_platform.dart';
import '../../domain/models/download_task.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import '../../domain/services/version_comparator.dart';
import '../widgets/fapps_focusable.dart';
import '../widgets/status_badge.dart';

/// Aba "Versões" listando compilações anteriores para rollback / downgrade ou atualização.
class VersionHistoryList extends StatelessWidget {
  const VersionHistoryList({
    super.key,
    required this.app,
    required this.platform,
    required this.installedInfo,
    required this.downloadState,
    required this.onSelectVersion,
    this.isTv = false,
  });

  final ManagedApp app;
  final DevicePlatform platform;
  final InstalledAppInfo installedInfo;
  final DownloadTaskState? downloadState;
  final ValueChanged<AppVersion> onSelectVersion;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final versions = app.versionsForPlatform(platform);
    if (versions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(FappsSpacing.xl),
        decoration: BoxDecoration(
          color: FappsColors.darkCharcoal,
          borderRadius: FappsRadii.brMd,
          border: Border.all(color: FappsColors.borderSubtle),
        ),
        child: const Text(
          'Nenhuma versão compatível com esta plataforma foi encontrada no manifesto.',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (platform.isAndroidFamily && installedInfo.isInstalled) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: FappsSpacing.md),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: FappsColors.statusWarningBg,
              borderRadius: FappsRadii.brSm,
              border: Border.all(color: FappsColors.statusWarning.withValues(alpha: 0.45)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: FappsColors.statusWarning),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No Android, ao fazer downgrade para uma versão anterior pode ser necessário desinstalar a versão atual primeiro.',
                    style: TextStyle(
                      fontFamily: FappsTypography.uiFamily,
                      fontSize: 12.5,
                      color: FappsColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: versions.length,
          separatorBuilder: (_, _) => const SizedBox(height: FappsSpacing.sm),
          itemBuilder: (context, index) {
            final version = versions[index];
            final artifact = version.artifactForPlatform(platform)!;
            final actionType = resolveVersionAction(
              installed: installedInfo,
              targetVersion: version,
            );
            final isLatest = index == 0;
            final isBusyThisVersion =
                downloadState?.isActive == true && downloadState?.version == version.version;

            return _VersionCard(
              version: version,
              artifact: artifact,
              actionType: actionType,
              isLatest: isLatest,
              isBusy: isBusyThisVersion,
              isTv: isTv,
              onPressed: () => onSelectVersion(version),
            );
          },
        ),
      ],
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.version,
    required this.artifact,
    required this.actionType,
    required this.isLatest,
    required this.isBusy,
    required this.isTv,
    required this.onPressed,
  });

  final AppVersion version;
  final PlatformArtifact artifact;
  final VersionActionType actionType;
  final bool isLatest;
  final bool isBusy;
  final bool isTv;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final String buttonLabel;
    final IconData buttonIcon;
    final Color buttonBg;
    final Color buttonFg;
    final bool canTrigger = !isBusy && actionType != VersionActionType.current;

    switch (actionType) {
      case VersionActionType.current:
        buttonLabel = 'Versão Atual';
        buttonIcon = Icons.check_circle_rounded;
        buttonBg = FappsColors.statusUpToDateBg;
        buttonFg = FappsColors.statusUpToDate;
      case VersionActionType.upgrade:
        buttonLabel = 'Atualizar';
        buttonIcon = Icons.arrow_upward_rounded;
        buttonBg = FappsColors.sophisticatedRed;
        buttonFg = FappsColors.pureWhite;
      case VersionActionType.install:
        buttonLabel = 'Instalar';
        buttonIcon = Icons.download_rounded;
        buttonBg = FappsColors.sophisticatedRed;
        buttonFg = FappsColors.pureWhite;
      case VersionActionType.downgrade:
        buttonLabel = 'Fazer Downgrade';
        buttonIcon = Icons.history_rounded;
        buttonBg = FappsColors.statusWarningBg;
        buttonFg = FappsColors.statusWarning;
    }

    return Container(
      padding: const EdgeInsets.all(FappsSpacing.md),
      decoration: BoxDecoration(
        color: FappsColors.darkCharcoal,
        borderRadius: FappsRadii.brMd,
        border: Border.all(
          color: actionType == VersionActionType.current
              ? FappsColors.statusUpToDate.withValues(alpha: 0.45)
              : (isLatest ? FappsColors.borderStrong : FappsColors.borderSubtle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'v${version.version}',
                    style: FappsTypography.mono(
                      size: isTv ? 18 : 16,
                      weight: FontWeight.w600,
                      color: FappsColors.pureWhite,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isLatest)
                    const StatusBadge(
                      label: 'MAIS RECENTE',
                      foreground: FappsColors.pureWhite,
                      background: FappsColors.sophisticatedRed,
                    )
                  else if (version.isLegacy)
                    StatusBadge(
                      label: 'LEGADO',
                      foreground: FappsColors.statusWarning,
                      background: FappsColors.statusWarningBg,
                      borderColor: FappsColors.statusWarning.withValues(alpha: 0.4),
                    ),
                  const SizedBox(width: 6),
                  StatusBadge.platform(artifact.installerType.badgeLabel),
                ],
              ),
              FappsFocusable(
                isTv: isTv,
                onPressed: canTrigger ? onPressed : null,
                borderRadius: FappsRadii.brSm,
                backgroundColor: buttonBg,
                focusedBackgroundColor: actionType == VersionActionType.downgrade
                    ? FappsColors.statusWarning.withValues(alpha: 0.28)
                    : FappsColors.sophisticatedRedHover,
                borderColor: actionType == VersionActionType.downgrade
                    ? FappsColors.statusWarning.withValues(alpha: 0.55)
                    : (actionType == VersionActionType.current
                        ? FappsColors.statusUpToDate.withValues(alpha: 0.45)
                        : Colors.transparent),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                semanticLabel: '$buttonLabel ${version.version}',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isBusy)
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: buttonFg,
                        ),
                      )
                    else
                      Icon(buttonIcon, size: 15, color: buttonFg),
                    const SizedBox(width: 6),
                    Text(
                      isBusy ? 'Baixando...' : buttonLabel,
                      style: TextStyle(
                        fontFamily: FappsTypography.uiFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: buttonFg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetaChip(
                icon: Icons.calendar_today_rounded,
                label: formatDatePtBr(version.releaseDate),
              ),
              _MetaChip(
                icon: Icons.storage_rounded,
                label: formatBytes(artifact.sizeBytes),
              ),
              if (version.versionCode > 0)
                _MetaChip(
                  icon: Icons.tag_rounded,
                  label: 'build ${version.versionCode}',
                  mono: true,
                ),
              if (artifact.sha256.isNotEmpty)
                InkWell(
                  borderRadius: FappsRadii.brXs,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: artifact.sha256));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Hash SHA-256 copiado para a área de transferência.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: _MetaChip(
                      icon: Icons.fingerprint_rounded,
                      label: 'SHA-256: ${shortSha256(artifact.sha256)}',
                      mono: true,
                    ),
                  ),
                ),
            ],
          ),
          if (version.changelog.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 10),
            for (final line in version.changelog)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: SizedBox(
                        width: 5,
                        height: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: FappsColors.sophisticatedRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        line,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: FappsColors.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.mono = false,
  });

  final IconData icon;
  final String label;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: FappsColors.textMuted),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: mono
                ? FappsTypography.mono(size: 11, color: FappsColors.textMuted)
                : Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
