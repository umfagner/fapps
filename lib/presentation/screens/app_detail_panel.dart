import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/device_platform.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import '../state/hub_controller.dart';
import '../widgets/app_action_button.dart';
import '../widgets/app_artwork.dart';
import '../widgets/app_screenshot_gallery.dart';
import '../widgets/fapps_focusable.dart';
import '../widgets/status_badge.dart';
import 'version_history_list.dart';

class AppDetailPanel extends StatefulWidget {
  const AppDetailPanel({
    super.key,
    required this.controller,
    required this.app,
    required this.onInstallVersion,
    this.onBack,
    this.isTv = false,
  });

  final HubController controller;
  final ManagedApp app;
  final Future<void> Function(ManagedApp app, AppVersion version) onInstallVersion;
  final VoidCallback? onBack;
  final bool isTv;

  @override
  State<AppDetailPanel> createState() => _AppDetailPanelState();
}

class _AppDetailPanelState extends State<AppDetailPanel> {
  int _selectedTab = 0; // 0 = Visão Geral, 1 = Versões

  @override
  void didUpdateWidget(covariant AppDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.id != widget.app.id) {
      _selectedTab = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final app = widget.app;
    final platform = c.platform;
    final installed = c.installedInfoFor(app);
    final status = c.statusFor(app);
    final latest = app.latestVersionForPlatform(platform);
    final latestArtifact = latest?.artifactForPlatform(platform);
    final download = c.downloadFor(app.id);

    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isTv ? FappsSpacing.xl : FappsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.onBack != null) ...[
            FappsFocusable(
              isTv: widget.isTv,
              onPressed: widget.onBack,
              borderRadius: FappsRadii.brSm,
              backgroundColor: FappsColors.darkCharcoal,
              borderColor: FappsColors.borderSubtle,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              semanticLabel: 'Voltar',
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_rounded, size: 18, color: FappsColors.pureWhite),
                  SizedBox(width: 6),
                  Text(
                    'Voltar',
                    style: TextStyle(
                      fontFamily: FappsTypography.uiFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: FappsColors.pureWhite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: FappsSpacing.md),
          ],
          AppHeroBanner(
            app: app,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 18,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppArtworkIcon(app: app, size: widget.isTv ? 84 : 74),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 220, maxWidth: 580),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge.forInstallStatus(status),
                              StatusBadge.platform(platform.shortLabel),
                              StatusBadge(
                                label: app.category.toUpperCase(),
                                foreground: FappsColors.textSecondary,
                                background: FappsColors.surfaceSubtle,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            app.name,
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                  color: FappsColors.pureWhite,
                                ),
                          ),
                          if (app.tagline.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              app.tagline,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: FappsColors.textSecondary,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FappsSpacing.lg),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (latest != null)
                      AppActionButton(
                        status: status,
                        downloadState: download,
                        isTv: widget.isTv,
                        onInstall: () => widget.onInstallVersion(app, latest),
                        onUpdate: () => widget.onInstallVersion(app, latest),
                        onOpen: () => c.launchApp(app),
                        onCancel: () => c.cancelDownload(app.id),
                      ),
                    _VersionStatusChip(
                      label: 'INSTALADA',
                      value: installed.displayVersion,
                      subValue: installed.isInstalled ? installed.detectionSource : null,
                    ),
                    if (latest != null)
                      _VersionStatusChip(
                        label: 'DISPONÍVEL',
                        value: 'v${latest.version}',
                        highlight: status == AppInstallStatus.updateAvailable,
                        subValue: latestArtifact != null
                            ? '${latestArtifact.installerType.badgeLabel} • ${formatBytes(latestArtifact.sizeBytes)}'
                            : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: FappsSpacing.lg),
          // Seletor de Abas estilizado FAPPS (totalmente focável via D-Pad)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: FappsColors.surfaceSidebar,
              borderRadius: FappsRadii.brMd,
              border: Border.all(color: FappsColors.borderSubtle),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _SegmentTab(
                  label: 'Visão Geral & Novidades',
                  icon: Icons.article_outlined,
                  selected: _selectedTab == 0,
                  isTv: widget.isTv,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                _SegmentTab(
                  label: 'Versões (${app.versionsForPlatform(platform).length})',
                  icon: Icons.history_rounded,
                  selected: _selectedTab == 1,
                  isTv: widget.isTv,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: FappsSpacing.lg),
          if (_selectedTab == 0)
            _OverviewTab(
              app: app,
              platform: platform,
              latest: latest,
              latestArtifact: latestArtifact,
              installed: installed,
              isTv: widget.isTv,
            )
          else
            VersionHistoryList(
              app: app,
              platform: platform,
              installedInfo: installed,
              downloadState: download,
              isTv: widget.isTv,
              onSelectVersion: (version) => widget.onInstallVersion(app, version),
            ),
          const SizedBox(height: FappsSpacing.xxl),
        ],
      ),
    );
  }
}

class _VersionStatusChip extends StatelessWidget {
  const _VersionStatusChip({
    required this.label,
    required this.value,
    this.subValue,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? subValue;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: highlight
            ? FappsColors.sophisticatedRed.withValues(alpha: 0.14)
            : FappsColors.deepBlack.withValues(alpha: 0.55),
        borderRadius: FappsRadii.brSm,
        border: Border.all(
          color: highlight
              ? FappsColors.sophisticatedRed.withValues(alpha: 0.65)
              : FappsColors.borderStrong,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: FappsTypography.mono(
              size: 9.5,
              weight: FontWeight.w600,
              color: highlight ? FappsColors.sophisticatedRedHover : FappsColors.textMuted,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: FappsTypography.mono(
              size: 14,
              weight: FontWeight.w600,
              color: FappsColors.pureWhite,
            ),
          ),
          if (subValue != null && subValue!.isNotEmpty) ...[
            const SizedBox(height: 1),
            Text(
              subValue!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isTv,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool isTv;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FappsFocusable(
      isTv: isTv,
      selected: selected,
      onPressed: onTap,
      borderRadius: FappsRadii.brSm,
      backgroundColor: selected ? FappsColors.sophisticatedRed : Colors.transparent,
      selectedBackgroundColor: FappsColors.sophisticatedRed,
      focusedBackgroundColor: selected
          ? FappsColors.sophisticatedRedHover
          : FappsColors.surfaceElevated,
      borderColor: Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: isTv ? 18 : 14,
        vertical: isTv ? 11 : 9,
      ),
      scaleOnFocus: false,
      semanticLabel: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: selected ? FappsColors.pureWhite : FappsColors.textSecondary,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontFamily: FappsTypography.uiFamily,
              fontSize: isTv ? 14 : 13,
              fontWeight: FontWeight.w600,
              color: selected ? FappsColors.pureWhite : FappsColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _highlightIcon(String key) {
  switch (key.toLowerCase()) {
    case 'shield':
    case 'security':
      return Icons.shield_rounded;
    case 'offline':
      return Icons.cloud_off_rounded;
    case 'sync':
    case 'update':
      return Icons.sync_rounded;
    case 'history':
    case 'rollback':
      return Icons.history_rounded;
    case 'tv':
      return Icons.tv_rounded;
    case 'speed':
    case 'bolt':
      return Icons.bolt_rounded;
    case 'video':
    case 'play':
      return Icons.play_circle_filled_rounded;
    case 'movie':
      return Icons.movie_creation_rounded;
    case 'live':
      return Icons.live_tv_rounded;
    case 'doc':
    case 'edit':
      return Icons.description_rounded;
    case 'math':
    case 'formula':
      return Icons.functions_rounded;
    case 'draw':
    case 'pen':
      return Icons.draw_rounded;
    case 'ai':
    case 'sparkles':
      return Icons.auto_awesome_rounded;
    case 'gallery':
    case 'photo':
      return Icons.photo_library_rounded;
    case 'privacy':
    case 'lock':
      return Icons.lock_rounded;
    case 'music':
    case 'chords':
      return Icons.music_note_rounded;
    case 'tune':
    case 'tuner':
      return Icons.tune_rounded;
    case 'scroll':
      return Icons.swap_vert_rounded;
    case 'finance':
    case 'wallet':
      return Icons.account_balance_wallet_rounded;
    case 'category':
    case 'tag':
      return Icons.label_rounded;
    case 'bank':
      return Icons.account_balance_rounded;
    case 'qr':
    case 'wifi':
      return Icons.qr_code_2_rounded;
    case 'chart':
    case 'dre':
      return Icons.bar_chart_rounded;
    case 'approval':
    case 'check':
      return Icons.fact_check_rounded;
    case 'fitness':
    case 'dumbbell':
      return Icons.fitness_center_rounded;
    case 'body':
    case 'muscle':
      return Icons.accessibility_new_rounded;
    case 'timer':
      return Icons.timer_rounded;
    case 'export':
      return Icons.file_download_rounded;
    default:
      return Icons.star_rounded;
  }
}

String _friendlyPlatformLabel(String raw) {
  switch (raw.toLowerCase()) {
    case 'windows':
      return 'Windows';
    case 'android':
      return 'Android';
    case 'android_tv':
      return 'Android TV';
    default:
      return raw;
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.app,
    required this.platform,
    required this.latest,
    required this.latestArtifact,
    required this.installed,
    required this.isTv,
  });

  final ManagedApp app;
  final DevicePlatform platform;
  final AppVersion? latest;
  final PlatformArtifact? latestArtifact;
  final InstalledAppInfo installed;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final accent = parseAppAccent(app.accentColorHex);
    final versionCount = app.versionsForPlatform(platform).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (app.screenshots.isNotEmpty) ...[
          AppScreenshotGallery(
            app: app,
            platform: platform,
            isTv: isTv,
          ),
          const SizedBox(height: FappsSpacing.md),
        ],
        _SectionCard(
          title: 'Sobre o aplicativo',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                app.effectiveDescription,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (app.tags.isNotEmpty) ...[
                const SizedBox(height: FappsSpacing.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in app.tags)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: FappsRadii.brPill,
                          border: Border.all(
                            color: accent.withValues(alpha: 0.42),
                          ),
                        ),
                        child: Text(
                          tag,
                          style: FappsTypography.mono(
                            size: 11,
                            weight: FontWeight.w600,
                            color: FappsColors.pureWhite,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: FappsSpacing.md),
        if (app.highlights.isNotEmpty) ...[
          _SectionCard(
            title: 'Principais recursos',
            child: LayoutBuilder(
              builder: (context, constraints) {
                final twoCols = constraints.maxWidth >= 560;
                if (!twoCols) {
                  return Column(
                    children: [
                      for (var i = 0; i < app.highlights.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _HighlightCard(
                          highlight: app.highlights[i],
                          accent: accent,
                        ),
                      ],
                    ],
                  );
                }

                final rows = <Widget>[];
                for (var i = 0; i < app.highlights.length; i += 2) {
                  if (i > 0) rows.add(const SizedBox(height: 10));
                  rows.add(
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _HighlightCard(
                              highlight: app.highlights[i],
                              accent: accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: (i + 1 < app.highlights.length)
                                ? _HighlightCard(
                                    highlight: app.highlights[i + 1],
                                    accent: accent,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Column(children: rows);
              },
            ),
          ),
          const SizedBox(height: FappsSpacing.md),
        ],
        if (latest != null && latest!.changelog.isNotEmpty) ...[
          _SectionCard(
            title: 'Novidades da versão v${latest!.version}',
            trailing: Text(
              formatDatePtBr(latest!.releaseDate),
              style: FappsTypography.mono(size: 11.5, color: FappsColors.textMuted),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in latest!.changelog)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: SizedBox(
                            width: 6,
                            height: 6,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: FappsColors.sophisticatedRed,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: FappsColors.pureWhite.withValues(alpha: 0.9),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: FappsSpacing.md),
        ],
        _SectionCard(
          title: 'Ficha técnica e requisitos',
          child: Column(
            children: [
              _InfoRow(label: 'Desenvolvedor', value: app.developer),
              _InfoRow(label: 'Categoria', value: app.category),
              _InfoRow(
                label: 'Plataformas suportadas',
                value: app.platforms.map(_friendlyPlatformLabel).join(' • '),
              ),
              _InfoRow(
                label: 'Histórico disponível',
                value: '$versionCount ${versionCount == 1 ? 'versão' : 'versões'} (com rollback)',
              ),
              if (latest != null && latest!.releaseDate.isNotEmpty)
                _InfoRow(
                  label: 'Última atualização',
                  value: formatDatePtBr(latest!.releaseDate),
                ),
              for (final entry in app.specs.entries)
                _InfoRow(
                  label: entry.key,
                  value: entry.value,
                ),
              if (app.identifiers.androidPackageFor(platform) != null)
                _InfoRow(
                  label: platform == DevicePlatform.androidTv
                      ? 'Pacote Android TV'
                      : 'Pacote Android',
                  value: app.identifiers.androidPackageFor(platform)!,
                  mono: true,
                ),
              if (platform == DevicePlatform.windows &&
                  app.identifiers.windowsInstallDir != null &&
                  app.identifiers.windowsInstallDir!.isNotEmpty)
                _InfoRow(
                  label: 'Instalação Windows',
                  value: app.identifiers.windowsInstallDir!,
                  mono: true,
                ),
              if (latestArtifact != null && latestArtifact!.sha256.isNotEmpty)
                _InfoRow(
                  label: 'SHA-256 (Mais recente)',
                  value: shortSha256(latestArtifact!.sha256),
                  mono: true,
                ),
              _InfoRow(
                label: 'Origem da detecção',
                value: installed.isInstalled ? installed.detectionSource : 'Não instalado',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.highlight,
    required this.accent,
  });

  final AppHighlight highlight;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: FappsColors.surfaceElevated,
        borderRadius: FappsRadii.brSm,
        border: Border.all(color: FappsColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: FappsRadii.brXs,
              border: Border.all(
                color: accent.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              _highlightIcon(highlight.icon),
              size: 19,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlight.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: FappsColors.pureWhite,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  highlight.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: FappsColors.textSecondary,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(FappsSpacing.lg),
      decoration: BoxDecoration(
        color: FappsColors.darkCharcoal,
        borderRadius: FappsRadii.brMd,
        border: Border.all(color: FappsColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: FappsColors.pureWhite,
                      ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: mono
                  ? FappsTypography.mono(size: 12, color: FappsColors.textPrimary)
                  : Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: FappsColors.textPrimary,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
