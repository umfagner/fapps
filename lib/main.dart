import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/fapps_theme.dart';
import 'core/theme/fapps_tokens.dart';
import 'data/platform/platform_bridge_factory.dart';
import 'data/repositories/manifest_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/services/download_service.dart';
import 'presentation/screens/hub_shell.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/state/hub_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: FappsColors.deepBlack,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: FappsColors.deepBlack,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const FappsApp());
}

class FappsApp extends StatefulWidget {
  const FappsApp({
    super.key,
    this.controller,
    this.skipSplashDelay = false,
  });

  final HubController? controller;
  final bool skipSplashDelay;

  @override
  State<FappsApp> createState() => _FappsAppState();
}

class _FappsAppState extends State<FappsApp> {
  late final HubController _controller;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      final settingsRepo = SettingsRepository();
      _controller = HubController(
        platformBridge: createPlatformBridge(),
        settingsRepository: settingsRepo,
        manifestRepository: ManifestRepository(settingsRepository: settingsRepo),
        downloadService: DownloadService(),
      );
    }
    _controller.addListener(_handleUpdate);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final initFuture = _controller.initialize();
    if (widget.skipSplashDelay) {
      await initFuture;
    } else {
      await Future.wait<void>([
        initFuture,
        Future<void>.delayed(FappsDurations.splashMin),
      ]);
    }
    if (mounted) {
      setState(() => _showSplash = false);
    }
  }

  void _handleUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_handleUpdate);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTv = _controller.platform.isTv;

    return MaterialApp(
      title: '${AppConstants.appName} — ${AppConstants.appTagline}',
      debugShowCheckedModeBanner: false,
      theme: FappsTheme.dark(isTv: isTv),
      darkTheme: FappsTheme.dark(isTv: isTv),
      themeMode: ThemeMode.dark,
      home: AnimatedSwitcher(
        duration: FappsDurations.slow,
        child: _showSplash
            ? const SplashScreen(key: ValueKey('splash'))
            : HubShell(
                key: const ValueKey('hub'),
                controller: _controller,
              ),
      ),
    );
  }
}
