import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import '../state/hub_controller.dart';
import '../widgets/app_artwork.dart';
import '../widgets/fapps_brand.dart';
import '../widgets/fapps_focusable.dart';
import '../widgets/self_update_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/update_all_hero_card.dart';
import 'app_detail_panel.dart';
import 'settings_screen.dart';

/// Layout fixo com menu lateral para Windows Desktop e Android TV (D-Pad completo).
class DesktopTvHubView extends StatelessWidget {
  const DesktopTvHubView({
    super.key,
    required this.controller,
    required this.onInstallVersion,
    required this.onSelfUpdate,
    required this.isTv,
  });

  final HubController controller;
  final Future<void> Function(ManagedApp app, AppVersion version) onInstallVersion;
  final VoidCallback onSelfUpdate;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final sidebarWidth = isTv ? 304.0 : 280.0;

    return Row(
      children: [
        SizedBox(
          width: sidebarWidth,
          child: _FappsSidebar(
            controller: controller,
            isTv: isTv,
          ),
        ),
        const VerticalDivider(width: 1, thickness: 1, color: FappsColors.borderSubtle),
        Expanded(
          child: FappsAmbientBackground(
            intensity: 0.78,
            child: _buildMainPane(context),
          ),
        ),
      ],
    );
  }

  Widget _buildMainPane(BuildContext context) {
    final c = controller;
    final selectedApp = c.selectedApp;

    if (selectedApp != null && c.selectedSection == HubSection.apps) {
      return AppDetailPanel(
        controller: c,
        app: selectedApp,
        isTv: isTv,
        onInstallVersion: onInstallVersion,
        onBack: () => c.selectSection(HubSection.home),
      );
    }

    switch (c.selectedSection) {
      case HubSection.settings:
        return SettingsScreen(
          controller: c,
          isTv: isTv,
          onSelfUpdate: onSelfUpdate,
        );
      case HubSection.updates:
        return _UpdatesOverviewPane(
          controller: c,
          isTv: isTv,
          onInstallVersion: onInstallVersion,
          onSelfUpdate: onSelfUpdate,
        );
      case HubSection.home:
      case HubSection.apps:
        return _HomeDashboardPane(
          controller: c,
          isTv: isTv,
          onSelfUpdate: onSelfUpdate,
        );
    }
  }
}

class _FappsSidebar extends StatelessWidget {
  const _FappsSidebar({
    required this.controller,
    required this.isTv,
  });

  final HubController controller;
  final bool isTv;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final apps = c.filteredApps;

    return Container(
      color: FappsColors.surfaceSidebar,
      padding: EdgeInsets.symmetric(
        horizontal: isTv ? 18 : 16,
        vertical: isTv ? 24 : 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho da Marca
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FappsAppIcon(size: isTv ? 44 : 40),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: FappsWordmark(fontSize: 28, showSubtitle: true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusBadge.platform(c.platform.shortLabel),
                    StatusBadge(
                      label: c.manifestSource.label.toUpperCase(),
                      foreground: FappsColors.textMuted,
                      background: FappsColors.darkCharcoal,
                      borderColor: FappsColors.borderSubtle,
                      mono: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _SidebarNavItem(
            icon: Icons.home_rounded,
            label: 'Início',
            selected: c.selectedSection == HubSection.home,
            isTv: isTv,
            autofocus: isTv && c.selectedSection == HubSection.home,
            onTap: () => c.selectSection(HubSection.home),
          ),
          const SizedBox(height: 6),
          _SidebarNavItem(
            icon: Icons.system_update_alt_rounded,
            label: 'Atualizações',
            badgeCount: c.totalPendingUpdates,
            selected: c.selectedSection == HubSection.updates,
            isTv: isTv,
            onTap: () => c.selectSection(HubSection.updates),
          ),
          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'MEUS APLICATIVOS',
              style: FappsTypography.mono(
                size: 10.5,
                weight: FontWeight.w600,
                color: FappsColors.textMuted,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: apps.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      'Nenhum app compatível com ${c.platform.displayLabel}.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                : ListView.separated(
                    itemCount: apps.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final app = apps[index];
                      final installed = c.installedInfoFor(app);
                      final status = c.statusFor(app);
                      final isSelected = c.selectedSection == HubSection.apps &&
                          c.selectedAppId == app.id;
                      final hasUpdate = status == AppInstallStatus.updateAvailable;

                      return FappsFocusable(
                        isTv: isTv,
                        selected: isSelected,
                        onPressed: () => c.selectApp(app.id),
                        borderRadius: FappsRadii.brSm,
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: isTv ? 11 : 9,
                        ),
                        semanticLabel: app.name,
                        child: Row(
                          children: [
                            AppArtworkIcon(app: app, size: isTv ? 38 : 34),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: FappsTypography.uiFamily,
                                      fontSize: isTv ? 14.5 : 13.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: FappsColors.pureWhite,
                                    ),
                                  ),
                                  Text(
                                    installed.isInstalled
                                        ? installed.displayVersion
                                        : 'v${app.latestVersionForPlatform(c.platform)?.version ?? '-'}',
                                    style: FappsTypography.mono(
                                      size: 10.5,
                                      color: hasUpdate
                                          ? FappsColors.sophisticatedRedHover
                                          : FappsColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasUpdate)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: FappsColors.sophisticatedRed,
                                  shape: BoxShape.circle,
                                ),
                              )
                            else if (status == AppInstallStatus.upToDate)
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 15,
                                color: FappsColors.statusUpToDate,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          const Divider(height: 20),
          _SidebarNavItem(
            icon: Icons.sync_rounded,
            label: c.isSyncing ? 'Sincronizando...' : 'Sincronizar',
            isTv: isTv,
            onTap: c.isSyncing ? null : () => c.syncNow(),
          ),
          const SizedBox(height: 6),
          _SidebarNavItem(
            icon: Icons.settings_rounded,
            label: 'Configurações',
            selected: c.selectedSection == HubSection.settings,
            isTv: isTv,
            onTap: () => c.selectSection(HubSection.settings),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'FAPPS v${c.selfVersion}',
              style: FappsTypography.mono(size: 10.5, color: FappsColors.textDisabled),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.isTv,
    this.selected = false,
    this.autofocus = false,
    this.badgeCount = 0,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isTv;
  final bool selected;
  final bool autofocus;
  final int badgeCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FappsFocusable(
      isTv: isTv,
      autofocus: autofocus,
      selected: selected,
      onPressed: onTap,
      borderRadius: FappsRadii.brSm,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: isTv ? 12 : 10),
      semanticLabel: label,
      child: Row(
        children: [
          Icon(
            icon,
            size: isTv ? 21 : 19,
            color: selected ? FappsColors.sophisticatedRed : FappsColors.textSecondary,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: FappsTypography.uiFamily,
                fontSize: isTv ? 15 : 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? FappsColors.pureWhite : FappsColors.textSecondary,
              ),
            ),
          ),
          if (badgeCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: FappsColors.sophisticatedRed,
                borderRadius: FappsRadii.brPill,
              ),
              child: Text(
                '$badgeCount',
                style: FappsTypography.mono(
                  size: 11,
                  weight: FontWeight.w700,
                  color: FappsColors.pureWhite,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeDashboardPane extends StatelessWidget {
  const _HomeDashboardPane({
    required this.controller,
    required this.isTv,
    required this.onSelfUpdate,
  });

  final HubController controller;
  final bool isTv;
  final VoidCallback onSelfUpdate;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final apps = c.filteredApps;
    final recents = c.recentUpdates;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isTv ? FappsSpacing.xl : FappsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Central de Aplicativos',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${apps.length} ${apps.length == 1 ? 'aplicativo compatível' : 'aplicativos compatíveis'} com ${c.platform.displayLabel} • Sincronizado em ${formatDateTimePtBr(c.lastSync)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const FappsUpdateHubPill(),
            ],
          ),
          const SizedBox(height: FappsSpacing.lg),

          if (c.selfUpdateAvailable && c.latestSelfVersion != null) ...[
            SelfUpdateBanner(
              currentVersion: c.selfVersion,
              latestVersion: c.latestSelfVersion!,
              downloadState: c.downloadFor(c.selfApp?.id ?? ''),
              isTv: isTv,
              onUpdateNow: onSelfUpdate,
            ),
            const SizedBox(height: FappsSpacing.md),
          ],

          UpdateAllHeroCard(
            pendingCount: c.totalPendingUpdates,
            totalApps: apps.length,
            isUpdatingAll: c.isUpdatingAll,
            isTv: isTv,
            onUpdateAll: () => c.updateAll(),
          ),
          const SizedBox(height: FappsSpacing.xl),

          LayoutBuilder(
            builder: (context, constraints) {
              final showSideTimeline = constraints.maxWidth >= 780;
              final gridSection = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Meus Aplicativos',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: FappsSpacing.sm),
                  if (apps.isEmpty)
                    _EmptyPlatformCatalogCard(
                      platformLabel: c.platform.displayLabel,
                      otherApps: (c.manifest?.apps ?? const <ManagedApp>[])
                          .where((a) => !a.isSelf && a.id != c.manifest?.selfAppId)
                          .toList(growable: false),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: constraints.maxWidth >= 600 ? 2 : 1,
                        crossAxisSpacing: FappsSpacing.md,
                        mainAxisSpacing: FappsSpacing.md,
                        mainAxisExtent: isTv ? 326 : 296,
                      ),
                      itemCount: apps.length,
                      itemBuilder: (context, index) {
                        final app = apps[index];
                        return _DesktopAppCard(
                          controller: c,
                          app: app,
                          isTv: isTv,
                          onTap: () => c.selectApp(app.id),
                        );
                      },
                    ),
                ],
              );

              if (!showSideTimeline) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    gridSection,
                    const SizedBox(height: FappsSpacing.xl),
                    _RecentUpdatesTimeline(
                      entries: recents,
                      isTv: isTv,
                      onSelectApp: (id) => c.selectApp(id),
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: gridSection),
                  const SizedBox(width: FappsSpacing.lg),
                  Expanded(
                    flex: 3,
                    child: _RecentUpdatesTimeline(
                      entries: recents,
                      isTv: isTv,
                      onSelectApp: (id) => c.selectApp(id),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DesktopAppCard extends StatelessWidget {
  const _DesktopAppCard({
    required this.controller,
    required this.app,
    required this.isTv,
    required this.onTap,
  });

  final HubController controller;
  final ManagedApp app;
  final bool isTv;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final platform = controller.platform;
    final installed = controller.installedInfoFor(app);
    final status = controller.statusFor(app);
    final latest = app.latestVersionForPlatform(platform);
    final artifact = latest?.artifactForPlatform(platform);
    final screenCount = app.screenshots.length;

    return FappsFocusable(
      isTv: isTv,
      onPressed: onTap,
      borderRadius: FappsRadii.brMd,
      backgroundColor: FappsColors.darkCharcoal,
      borderColor: FappsColors.borderSubtle,
      padding: EdgeInsets.zero,
      semanticLabel: app.name,
      child: ClipRRect(
        borderRadius: FappsRadii.brMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPreviewCover(
              app: app,
              height: isTv ? 114 : 104,
              isTv: isTv,
              topRight: StatusBadge.forInstallStatus(status),
              bottomLeft: screenCount > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: FappsColors.deepBlack.withValues(alpha: 0.78),
                        borderRadius: FappsRadii.brXs,
                        border: Border.all(
                          color: FappsColors.pureWhite.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_library_outlined,
                            size: 11,
                            color: FappsColors.pureWhite,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            screenCount == 1 ? '1 TELA' : '$screenCount TELAS',
                            style: FappsTypography.mono(
                              size: 9.5,
                              weight: FontWeight.w600,
                              color: FappsColors.pureWhite,
                            ),
                          ),
                        ],
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(FappsSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppArtworkIcon(app: app, size: isTv ? 46 : 42),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: FappsColors.pureWhite,
                                    ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                app.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Text(
                        app.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: FappsColors.textSecondary,
                            ),
                      ),
                    ),
                    const Divider(height: 14),
                    Row(
                      children: [
                        VersionPill(
                          version: installed.isInstalled
                              ? installed.displayVersion
                              : 'v${latest?.version ?? '-'}',
                          isHighlighted: status == AppInstallStatus.updateAvailable,
                        ),
                        const SizedBox(width: 8),
                        if (artifact != null)
                          Expanded(
                            child: Text(
                              '${artifact.installerType.badgeLabel} • ${formatBytes(artifact.sizeBytes)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FappsTypography.mono(
                                size: 10.5,
                                color: FappsColors.textMuted,
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: FappsColors.textMuted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentUpdatesTimeline extends StatelessWidget {
  const _RecentUpdatesTimeline({
    required this.entries,
    required this.isTv,
    required this.onSelectApp,
  });

  final List<({ManagedApp app, AppVersion version})> entries;
  final bool isTv;
  final ValueChanged<String> onSelectApp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(FappsSpacing.md),
      decoration: BoxDecoration(
        color: FappsColors.darkCharcoal,
        borderRadius: FappsRadii.brMd,
        border: Border.all(color: FappsColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Atualizações Recentes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: FappsColors.pureWhite,
                ),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Text('Sem lançamentos recentes.', style: Theme.of(context).textTheme.bodySmall)
          else
            for (final entry in entries) ...[
              FappsFocusable(
                isTv: isTv,
                onPressed: () => onSelectApp(entry.app.id),
                borderRadius: FappsRadii.brSm,
                padding: const EdgeInsets.all(8),
                scaleOnFocus: false,
                semanticLabel: '${entry.app.name} versão ${entry.version.version}',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: SizedBox(
                        width: 7,
                        height: 7,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.app.name,
                            style: const TextStyle(
                              fontFamily: FappsTypography.uiFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: FappsColors.pureWhite,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'v${entry.version.version} • ${formatDatePtBr(entry.version.releaseDate)}',
                            style: FappsTypography.mono(
                              size: 10.5,
                              color: FappsColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
            ],
        ],
      ),
    );
  }
}

class _UpdatesOverviewPane extends StatelessWidget {
  const _UpdatesOverviewPane({
    required this.controller,
    required this.isTv,
    required this.onInstallVersion,
    required this.onSelfUpdate,
  });

  final HubController controller;
  final bool isTv;
  final Future<void> Function(ManagedApp app, AppVersion version) onInstallVersion;
  final VoidCallback onSelfUpdate;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final updates = c.appsWithUpdates;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isTv ? FappsSpacing.xl : FappsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Atualizações', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 4),
          Text(
            'Centralize atualizações pendentes e a auto-atualização da própria FAPPS.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: FappsSpacing.lg),
          if (c.selfUpdateAvailable && c.latestSelfVersion != null) ...[
            SelfUpdateBanner(
              currentVersion: c.selfVersion,
              latestVersion: c.latestSelfVersion!,
              downloadState: c.downloadFor(c.selfApp?.id ?? ''),
              isTv: isTv,
              onUpdateNow: onSelfUpdate,
            ),
            const SizedBox(height: FappsSpacing.md),
          ],
          UpdateAllHeroCard(
            pendingCount: c.totalPendingUpdates,
            totalApps: c.filteredApps.length,
            isUpdatingAll: c.isUpdatingAll,
            isTv: isTv,
            onUpdateAll: () => c.updateAll(),
          ),
          const SizedBox(height: FappsSpacing.lg),
          if (updates.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(FappsSpacing.xl),
              decoration: BoxDecoration(
                color: FappsColors.darkCharcoal,
                borderRadius: FappsRadii.brMd,
                border: Border.all(color: FappsColors.borderSubtle),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: FappsColors.statusUpToDate),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Todos os aplicativos instalados já estão na versão mais recente.',
                    ),
                  ),
                ],
              ),
            )
          else
            for (final app in updates) ...[
              Container(
                margin: const EdgeInsets.only(bottom: FappsSpacing.sm),
                padding: const EdgeInsets.all(FappsSpacing.md),
                decoration: BoxDecoration(
                  color: FappsColors.darkCharcoal,
                  borderRadius: FappsRadii.brMd,
                  border: Border.all(color: FappsColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    AppArtworkIcon(app: app, size: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(app.name, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${c.installedInfoFor(app).displayVersion} → v${app.latestVersionForPlatform(c.platform)?.version ?? ''}',
                            style: FappsTypography.mono(
                              size: 11.5,
                              color: FappsColors.sophisticatedRedHover,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FappsFocusable(
                      isTv: isTv,
                      onPressed: () {
                        final latest = app.latestVersionForPlatform(c.platform);
                        if (latest != null) onInstallVersion(app, latest);
                      },
                      borderRadius: FappsRadii.brSm,
                      backgroundColor: FappsColors.sophisticatedRed,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      semanticLabel: 'Atualizar ${app.name}',
                      child: const Text(
                        'Atualizar',
                        style: TextStyle(
                          fontFamily: FappsTypography.uiFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: FappsColors.pureWhite,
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

class _EmptyPlatformCatalogCard extends StatelessWidget {
  const _EmptyPlatformCatalogCard({
    required this.platformLabel,
    required this.otherApps,
  });

  final String platformLabel;
  final List<ManagedApp> otherApps;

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
              const Icon(Icons.info_outline_rounded, color: FappsColors.sophisticatedRed, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Nenhum instalador para $platformLabel publicado ainda',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: FappsColors.pureWhite,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            otherApps.isEmpty
                ? 'Adicione pacotes compatíveis com $platformLabel no manifesto para instalá-los por aqui.'
                : 'Os aplicativos abaixo estão disponíveis no seu catálogo para Android / Android TV. Quando você publicar versões Windows (.exe/.msi/.zip), elas aparecerão automaticamente aqui.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (otherApps.isNotEmpty) ...[
            const SizedBox(height: FappsSpacing.md),
            const Divider(),
            const SizedBox(height: FappsSpacing.sm),
            for (final app in otherApps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    AppArtworkIcon(app: app, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.name,
                            style: const TextStyle(
                              fontFamily: FappsTypography.uiFamily,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: FappsColors.pureWhite,
                            ),
                          ),
                          Text(
                            app.tagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final plat in app.platforms)
                          StatusBadge.platform(
                            plat == 'android_tv' ? 'TV' : plat.toUpperCase(),
                          ),
                      ],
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
