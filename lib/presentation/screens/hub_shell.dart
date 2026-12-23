import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../domain/models/manifest_models.dart';
import '../state/hub_controller.dart';
import '../widgets/downgrade_dialog.dart';
import '../widgets/install_permission_dialog.dart';
import 'desktop_tv_hub_view.dart';
import 'mobile_hub_view.dart';

class HubShell extends StatefulWidget {
  const HubShell({super.key, required this.controller});

  final HubController controller;

  @override
  State<HubShell> createState() => _HubShellState();
}

class _HubShellState extends State<HubShell> with WidgetsBindingObserver {
  String? _lastShownStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.controller.onAppResumed();
    }
  }

  void _onControllerChanged() {
    final msg = widget.controller.statusMessage;
    if (msg != null && msg != _lastShownStatus && mounted) {
      _lastShownStatus = msg;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
      widget.controller.clearStatusMessage();
      _lastShownStatus = null;
    }
  }

  Future<void> _handleInstallVersion(ManagedApp app, AppVersion version) async {
    final c = widget.controller;
    final outcome = await c.installVersion(app, version);
    if (!mounted) return;

    if (outcome == InstallRequestOutcome.needsDowngradeConfirm) {
      final installed = c.installedInfoFor(app);
      final choice = await showDowngradeDialog(
        context: context,
        app: app,
        currentVersion: installed.versionName ?? 'atual',
        targetVersion: version,
      );
      if (!mounted) return;
      if (choice == DowngradeDialogResult.uninstallAndInstall) {
        await c.uninstallForDowngrade(app, version);
      } else if (choice == DowngradeDialogResult.tryDirectInstall) {
        await _handleInstallVersionDirect(app, version);
      }
      return;
    }

    if (outcome == InstallRequestOutcome.needsInstallPermission) {
      final openSettings = await showInstallPermissionDialog(context: context);
      if (openSettings == true) {
        await c.openInstallPermissionSettings();
      }
    }
  }

  Future<void> _handleInstallVersionDirect(ManagedApp app, AppVersion version) async {
    final outcome = await widget.controller.installVersion(
      app,
      version,
      confirmedDowngrade: true,
    );
    if (!mounted) return;
    if (outcome == InstallRequestOutcome.needsInstallPermission) {
      final openSettings = await showInstallPermissionDialog(context: context);
      if (openSettings == true) {
        await widget.controller.openInstallPermissionSettings();
      }
    }
  }

  Future<void> _handleSelfUpdate() async {
    final outcome = await widget.controller.triggerSelfUpdate();
    if (!mounted) return;
    if (outcome == InstallRequestOutcome.needsInstallPermission) {
      final openSettings = await showInstallPermissionDialog(context: context);
      if (openSettings == true) {
        await widget.controller.openInstallPermissionSettings();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isTv = c.platform.isTv;

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
      },
      child: PopScope(
        canPop: c.selectedAppId == null && c.selectedSection == HubSection.home,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (c.selectedAppId != null) {
            c.selectApp(null);
          } else if (c.selectedSection != HubSection.home) {
            c.selectSection(HubSection.home);
          }
        },
        child: Scaffold(
          backgroundColor: FappsColors.deepBlack,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final useDesktopLayout =
                  isTv || c.platform.isDesktop || constraints.maxWidth >= 900;

              if (useDesktopLayout) {
                return DesktopTvHubView(
                  controller: c,
                  isTv: isTv,
                  onInstallVersion: _handleInstallVersion,
                  onSelfUpdate: _handleSelfUpdate,
                );
              }

              return MobileHubView(
                controller: c,
                onInstallVersion: _handleInstallVersion,
                onSelfUpdate: _handleSelfUpdate,
              );
            },
          ),
        ),
      ),
    );
  }
}
