import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/installed_app_info.dart';
import '../../domain/models/manifest_models.dart';
import '../state/hub_controller.dart';
import '../widgets/app_artwork.dart';
import '../widgets/fapps_brand.dart';
import '../widgets/self_update_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/update_all_hero_card.dart';
import 'app_detail_panel.dart';
import 'settings_screen.dart';

/// Layout responsivo otimizado para toque (Android Mobile e Tablet).
class MobileHubView extends StatelessWidget {
  const MobileHubView({
    super.key,
    required this.controller,
    required this.onInstallVersion,
    required this.onSelfUpdate,
  });

  final HubController controller;
  final Future<void> Function(ManagedApp app, AppVersion version) onInstallVersion;
  final VoidCallback onSelfUpdate;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final selectedApp = c.selectedApp;

    if (selectedApp != null && c.selectedSection == HubSection.apps) {
      return Scaffold(
        backgroundColor: FappsColors.deepBlack,
        body: FappsAmbientBackground(
          intensity: 0.75,
          child: SafeArea(
            child: AppDetailPanel(
              controller: c,
              app: selectedApp,
              onInstallVersion: onInstallVersion,
              onBack: () => c.selectApp(null),
            ),
          ),
        ),
      );
    }

    int navIndex;
    switch (c.selectedSection) {
      case HubSection.home:
        navIndex = 0;
      case HubSection.apps:
        navIndex = 1;
      case HubSection.updates:
        navIndex = 2;
      case HubSection.settings:
        navIndex = 3;
    }

    return Scaffold(
      backgroundColor: FappsColors.deepBlack,
      appBar: AppBar(
        backgroundColor: FappsColors.deepBlack,
        title: Row(
          children: [
            const FappsAppIcon(size: 30),
            const SizedBox(width: 9),
            const FappsWordmark(fontSize: 22),
            const SizedBox(width: 8),
            StatusBadge.platform(c.platform.shortLabel),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sincronizar manifesto',
            onPressed: c.isSyncing ? null : () => c.syncNow(),
            icon: c.isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: FappsColors.sophisticatedRed,
                    ),
                  )
                : const Icon(Icons.sync_rounded, color: FappsColors.pureWhite),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: FappsAmbientBackground(
        intensity: 0.85,
        child: _buildTabBody(context),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: FappsColors.borderSubtle)),
        ),
        child: NavigationBar(
          selectedIndex: navIndex,
          onDestinationSelected: (idx) {
            switch (idx) {
              case 0:
                c.selectSection(HubSection.home);
              case 1:
                c.selectSection(HubSection.apps);
              case 2:
                c.selectSection(HubSection.updates);
              case 3:
                c.selectSection(HubSection.settings);
            }
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Início',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Apps',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: c.totalPendingUpdates > 0,
                backgroundColor: FappsColors.sophisticatedRed,
                label: Text('${c.totalPendingUpdates}'),
                child: const Icon(Icons.system_update_alt_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: c.totalPendingUpdates > 0,
                backgroundColor: FappsColors.sophisticatedRed,
                label: Text('${c.totalPendingUpdates}'),
                child: const Icon(Icons.system_update_alt_rounded),
              ),
              label: 'Atualizações',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Ajustes',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody(BuildContext context) {
    final c = controller;
    switch (c.selectedSection) {
      case HubSection.settings:
        return SettingsScreen(controller: c, onSelfUpdate: onSelfUpdate);
      case HubSection.updates:
        return _MobileUpdatesTab(
          controller: c,
          onInstallVersion: onInstallVersion,
          onSelfUpdate: onSelfUpdate,
        );
      case HubSection.apps:
        return _MobileAppsListTab(controller: c, showHero: false, onSelfUpdate: onSelfUpdate);
      case HubSection.home:
        return _MobileAppsListTab(controller: c, showHero: true, onSelfUpdate: onSelfUpdate);
    }
  }
}

class _MobileAppsListTab extends StatelessWidget {
  const _MobileAppsListTab({
    required this.controller,
    required this.showHero,
    required this.onSelfUpdate,
  });

  final HubController controller;
  final bool showHero;
  final VoidCallback onSelfUpdate;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final apps = c.filteredApps;

    return RefreshIndicator(
      color: FappsColors.sophisticatedRed,
      backgroundColor: FappsColors.darkCharcoal,
      onRefresh: () => c.syncNow(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTabletGrid = constraints.maxWidth >= 600;

          return ListView(
            padding: const EdgeInsets.all(FappsSpacing.md),
            children: [
              if (c.selfUpdateAvailable && c.latestSelfVersion != null) ...[
                SelfUpdateBanner(
                  currentVersion: c.selfVersion,
                  latestVersion: c.latestSelfVersion!,
                  downloadState: c.downloadFor(c.selfApp?.id ?? ''),
                  onUpdateNow: onSelfUpdate,
                ),
                const SizedBox(height: FappsSpacing.md),
              ],
              if (showHero) ...[
                UpdateAllHeroCard(
                  pendingCount: c.totalPendingUpdates,
                  totalApps: apps.length,
                  isUpdatingAll: c.isUpdatingAll,
                  compact: true,
                  onUpdateAll: () => c.updateAll(),
                ),
                const SizedBox(height: FappsSpacing.lg),
              ],
              Text(
                'Meus Aplicativos',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: FappsSpacing.sm),
              if (isTabletGrid)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: FappsSpacing.sm,
                    mainAxisSpacing: FappsSpacing.sm,
                    mainAxisExtent: 256,
                  ),
                  itemCount: apps.length,
                  itemBuilder: (context, index) => _MobileAppRow(
                    controller: c,
                    app: apps[index],
                    onTap: () => c.selectApp(apps[index].id),
                  ),
                )
              else
                for (final app in apps) ...[
                  _MobileAppRow(
                    controller: c,
                    app: app,
                    onTap: () => c.selectApp(app.id),
                  ),
                  const SizedBox(height: FappsSpacing.sm),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _MobileAppRow extends StatelessWidget {
  const _MobileAppRow({
    required this.controller,
    required this.app,
    required this.onTap,
  });

  final HubController controller;
  final ManagedApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final installed = controller.installedInfoFor(app);
    final status = controller.statusFor(app);
    final latest = app.latestVersionForPlatform(controller.platform);
    final artifact = latest?.artifactForPlatform(controller.platform);
    final download = controller.downloadFor(app.id);
    final screenCount = app.screenshots.length;

    return Material(
      color: FappsColors.darkCharcoal,
      borderRadius: FappsRadii.brMd,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: FappsRadii.brMd,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: FappsRadii.brMd,
            border: Border.all(
              color: status == AppInstallStatus.updateAvailable
                  ? FappsColors.sophisticatedRed.withValues(alpha: 0.45)
                  : FappsColors.borderSubtle,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPreviewCover(
                app: app,
                height: 112,
                topRight: StatusBadge.forInstallStatus(status),
                bottomLeft: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FappsColors.deepBlack.withValues(alpha: 0.78),
                    borderRadius: FappsRadii.brXs,
                    border: Border.all(
                      color: FappsColors.pureWhite.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Text(
                    screenCount > 0
                        ? '${app.category.toUpperCase()} • $screenCount ${screenCount == 1 ? 'TELA' : 'TELAS'}'
                        : app.category.toUpperCase(),
                    style: FappsTypography.mono(
                      size: 9.5,
                      weight: FontWeight.w600,
                      color: FappsColors.pureWhite,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppArtworkIcon(app: app, size: 46),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                app.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                installed.isInstalled
                                    ? '${installed.displayVersion} • ${status.label}'
                                    : 'v${latest?.version ?? '-'} • ${artifact != null ? formatBytes(artifact.sizeBytes) : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FappsTypography.mono(
                                  size: 11,
                                  color: status == AppInstallStatus.updateAvailable
                                      ? FappsColors.sophisticatedRedHover
                                      : FappsColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: status == AppInstallStatus.updateAvailable
                                ? FappsColors.sophisticatedRed
                                : FappsColors.surfaceElevated,
                            border: Border.all(
                              color: status == AppInstallStatus.updateAvailable
                                  ? Colors.transparent
                                  : FappsColors.borderStrong,
                            ),
                          ),
                          child: Icon(
                            status == AppInstallStatus.upToDate
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 17,
                            color: FappsColors.pureWhite,
                          ),
                        ),
                      ],
                    ),
                    if (app.tagline.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        app.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: FappsColors.textSecondary,
                            ),
                      ),
                    ],
                    if (download != null && download.isActive) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: FappsRadii.brPill,
                        child: LinearProgressIndicator(
                          value: download.progress,
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileUpdatesTab extends StatelessWidget {
  const _MobileUpdatesTab({
    required this.controller,
    required this.onInstallVersion,
    required this.onSelfUpdate,
  });

  final HubController controller;
  final Future<void> Function(ManagedApp app, AppVersion version) onInstallVersion;
  final VoidCallback onSelfUpdate;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final updates = c.appsWithUpdates;

    return ListView(
      padding: const EdgeInsets.all(FappsSpacing.md),
      children: [
        if (c.selfUpdateAvailable && c.latestSelfVersion != null) ...[
          SelfUpdateBanner(
            currentVersion: c.selfVersion,
            latestVersion: c.latestSelfVersion!,
            downloadState: c.downloadFor(c.selfApp?.id ?? ''),
            onUpdateNow: onSelfUpdate,
          ),
          const SizedBox(height: FappsSpacing.md),
        ],
        UpdateAllHeroCard(
          pendingCount: c.totalPendingUpdates,
          totalApps: c.filteredApps.length,
          isUpdatingAll: c.isUpdatingAll,
          compact: true,
          onUpdateAll: () => c.updateAll(),
        ),
        const SizedBox(height: FappsSpacing.lg),
        if (updates.isEmpty)
          Container(
            padding: const EdgeInsets.all(FappsSpacing.lg),
            decoration: BoxDecoration(
              color: FappsColors.darkCharcoal,
              borderRadius: FappsRadii.brMd,
              border: Border.all(color: FappsColors.borderSubtle),
            ),
            child: const Text(
              'Nenhuma atualização pendente para seus aplicativos instalados.',
            ),
          )
        else
          for (final app in updates) ...[
            _MobileAppRow(
              controller: c,
              app: app,
              onTap: () => c.selectApp(app.id),
            ),
            const SizedBox(height: FappsSpacing.sm),
          ],
      ],
    );
  }
}
