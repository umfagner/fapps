import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/fapps_tokens.dart';
import '../../core/theme/fapps_typography.dart';
import '../../domain/models/device_platform.dart';
import '../../domain/models/manifest_models.dart';
import 'app_artwork.dart';
import 'fapps_focusable.dart';
import 'status_badge.dart';

String _platformChipLabel(String raw) {
  switch (raw.toLowerCase()) {
    case 'windows':
      return 'WINDOWS';
    case 'android':
      return 'ANDROID';
    case 'android_tv':
      return 'ANDROID TV';
    default:
      return raw.toUpperCase();
  }
}

/// Galeria horizontal de prévias/capturas de tela com foco D-Pad, hover e visualizador em tela cheia.
class AppScreenshotGallery extends StatelessWidget {
  const AppScreenshotGallery({
    super.key,
    required this.app,
    required this.platform,
    this.isTv = false,
  });

  final ManagedApp app;
  final DevicePlatform platform;
  final bool isTv;

  void _openLightbox(BuildContext context, List<AppScreenshot> shots, int initialIndex) {
    showDialog<void>(
      context: context,
      barrierColor: FappsColors.deepBlack.withValues(alpha: 0.94),
      builder: (_) => AppScreenshotLightboxDialog(
        app: app,
        screenshots: shots,
        initialIndex: initialIndex,
        isTv: isTv,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shots = app.screenshotsForPlatform(platform);
    if (shots.isEmpty) return const SizedBox.shrink();

    final hasIllustrative = shots.any((s) => s.isIllustrative);
    final countLabel = shots.length == 1 ? '1 TELA' : '${shots.length} TELAS';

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
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Prévia das Telas',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: FappsColors.pureWhite,
                    ),
              ),
              StatusBadge(
                label: countLabel,
                foreground: FappsColors.textSecondary,
                background: FappsColors.surfaceSubtle,
                borderColor: FappsColors.borderStrong,
                mono: true,
              ),
              if (hasIllustrative)
                StatusBadge(
                  label: 'PRÉVIA ILUSTRATIVA',
                  foreground: FappsColors.statusWarning,
                  background: FappsColors.statusWarningBg,
                  borderColor: FappsColors.statusWarning.withValues(alpha: 0.45),
                  icon: Icons.auto_awesome_rounded,
                  mono: true,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Selecione qualquer imagem para ampliar em tela cheia.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: FappsSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < shots.length; i++) ...[
                  if (i > 0) const SizedBox(width: FappsSpacing.md),
                  _ScreenshotCard(
                    app: app,
                    screenshot: shots[i],
                    isTv: isTv,
                    onTap: () => _openLightbox(context, shots, i),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreenshotCard extends StatelessWidget {
  const _ScreenshotCard({
    required this.app,
    required this.screenshot,
    required this.isTv,
    required this.onTap,
  });

  final ManagedApp app;
  final AppScreenshot screenshot;
  final bool isTv;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = parseAppAccent(app.accentColorHex);
    final isPortrait = screenshot.isPortrait;
    final cardWidth = isPortrait ? (isTv ? 204.0 : 176.0) : (isTv ? 336.0 : 284.0);
    final imageHeight = isPortrait ? (isTv ? 248.0 : 214.0) : (isTv ? 189.0 : 160.0);

    return SizedBox(
      width: cardWidth,
      child: FappsFocusable(
        isTv: isTv,
        onPressed: onTap,
        borderRadius: FappsRadii.brMd,
        backgroundColor: FappsColors.surfaceElevated,
        borderColor: FappsColors.borderSubtle,
        padding: EdgeInsets.zero,
        scaleOnFocus: isTv,
        semanticLabel: screenshot.title.isNotEmpty
            ? 'Ampliar imagem ${screenshot.title}'
            : 'Ampliar imagem de ${app.name}',
        child: ClipRRect(
          borderRadius: FappsRadii.brMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: cardWidth,
                height: imageHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ScreenshotPlaceholder(
                      accent: accent,
                      title: screenshot.title,
                    ),
                    Image.network(
                      screenshot.url,
                      fit: BoxFit.cover,
                      cacheWidth: isTv ? 640 : 800,
                      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return _ScreenshotPlaceholder(
                          accent: accent,
                          title: screenshot.title,
                          isLoading: true,
                        );
                      },
                      errorBuilder: (_, _, _) => _ScreenshotPlaceholder(
                        accent: accent,
                        title: screenshot.title,
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x550A0A0A),
                            Colors.transparent,
                            Color(0x660A0A0A),
                          ],
                          stops: [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                    if (screenshot.platform != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: StatusBadge.platform(
                          _platformChipLabel(screenshot.platform!),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: FappsColors.deepBlack.withValues(alpha: 0.72),
                          borderRadius: FappsRadii.brXs,
                          border: Border.all(
                            color: FappsColors.pureWhite.withValues(alpha: 0.16),
                          ),
                        ),
                        child: const Icon(
                          Icons.open_in_full_rounded,
                          size: 14,
                          color: FappsColors.pureWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      screenshot.title.isNotEmpty ? screenshot.title : app.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: FappsColors.pureWhite,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    if (screenshot.caption.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        screenshot.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: FappsColors.textSecondary,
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

class _ScreenshotPlaceholder extends StatelessWidget {
  const _ScreenshotPlaceholder({
    required this.accent,
    required this.title,
    this.isLoading = false,
  });

  final Color accent;
  final String title;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.2),
            FappsColors.darkCharcoal,
            FappsColors.deepBlack,
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLoading ? Icons.image_outlined : Icons.preview_rounded,
                size: 28,
                color: accent.withValues(alpha: 0.85),
              ),
              if (title.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: FappsTypography.mono(
                    size: 10.5,
                    color: FappsColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Visualizador em tela cheia (Lightbox) com zoom, suporte a setas do teclado / D-Pad e Esc/Voltar.
class AppScreenshotLightboxDialog extends StatefulWidget {
  const AppScreenshotLightboxDialog({
    super.key,
    required this.app,
    required this.screenshots,
    required this.initialIndex,
    this.isTv = false,
  });

  final ManagedApp app;
  final List<AppScreenshot> screenshots;
  final int initialIndex;
  final bool isTv;

  @override
  State<AppScreenshotLightboxDialog> createState() => _AppScreenshotLightboxDialogState();
}

class _AppScreenshotLightboxDialogState extends State<AppScreenshotLightboxDialog> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.screenshots.length - 1);
  }

  void _previous() {
    if (widget.screenshots.length <= 1) return;
    setState(() {
      _currentIndex = (_currentIndex - 1 + widget.screenshots.length) % widget.screenshots.length;
    });
  }

  void _next() {
    if (widget.screenshots.length <= 1) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % widget.screenshots.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final shot = widget.screenshots[_currentIndex];
    final accent = parseAppAccent(widget.app.accentColorHex);
    final total = widget.screenshots.length;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previous,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.goBack): () => Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(FappsSpacing.md),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120, maxHeight: 740),
            child: Container(
              padding: const EdgeInsets.all(FappsSpacing.lg),
              decoration: BoxDecoration(
                color: FappsColors.darkCharcoal,
                borderRadius: FappsRadii.brLg,
                border: Border.all(color: FappsColors.borderStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cabeçalho
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  widget.app.name,
                                  style: FappsTypography.mono(
                                    size: 11.5,
                                    weight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                                StatusBadge(
                                  label: '${_currentIndex + 1} / $total',
                                  foreground: FappsColors.pureWhite,
                                  background: FappsColors.surfaceSubtle,
                                  borderColor: FappsColors.borderStrong,
                                  mono: true,
                                ),
                                if (shot.platform != null)
                                  StatusBadge.platform(
                                    _platformChipLabel(shot.platform!),
                                  ),
                                if (shot.isIllustrative)
                                  StatusBadge(
                                    label: 'PRÉVIA ILUSTRATIVA',
                                    foreground: FappsColors.statusWarning,
                                    background: FappsColors.statusWarningBg,
                                    borderColor: FappsColors.statusWarning.withValues(alpha: 0.45),
                                    mono: true,
                                  ),
                              ],
                            ),
                            if (shot.title.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                shot.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: FappsColors.pureWhite,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FappsFocusable(
                        autofocus: true,
                        isTv: widget.isTv,
                        onPressed: () => Navigator.of(context).pop(),
                        borderRadius: FappsRadii.brSm,
                        backgroundColor: FappsColors.surfaceElevated,
                        borderColor: FappsColors.borderStrong,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        scaleOnFocus: false,
                        semanticLabel: 'Fechar visualização',
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.close_rounded, size: 17, color: FappsColors.pureWhite),
                            SizedBox(width: 6),
                            Text(
                              'Fechar',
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
                    ],
                  ),
                  const SizedBox(height: FappsSpacing.md),
                  // Imagem principal com zoom
                  Expanded(
                    child: ClipRRect(
                      borderRadius: FappsRadii.brMd,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: FappsColors.deepBlack,
                          border: Border.all(color: FappsColors.borderSubtle),
                          borderRadius: FappsRadii.brMd,
                        ),
                        child: InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 3.0,
                          child: Center(
                            child: Image.network(
                              shot.url,
                              key: ValueKey<String>(shot.url),
                              fit: BoxFit.contain,
                              cacheWidth: 1280,
                              errorBuilder: (_, _, _) => _ScreenshotPlaceholder(
                                accent: accent,
                                title: shot.title.isNotEmpty ? shot.title : widget.app.name,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: FappsSpacing.md),
                  // Rodapé com legenda, indicadores e navegação
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (shot.caption.isNotEmpty)
                              Text(
                                shot.caption,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: FappsColors.textSecondary,
                                    ),
                              ),
                            if (total > 1) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < total; i++)
                                    AnimatedContainer(
                                      duration: FappsDurations.fast,
                                      width: i == _currentIndex ? 22 : 7,
                                      height: 7,
                                      margin: const EdgeInsets.only(right: 6),
                                      decoration: BoxDecoration(
                                        borderRadius: FappsRadii.brPill,
                                        color: i == _currentIndex
                                            ? FappsColors.sophisticatedRed
                                            : FappsColors.borderStrong,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (total > 1)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FappsFocusable(
                              isTv: widget.isTv,
                              onPressed: _previous,
                              borderRadius: FappsRadii.brSm,
                              backgroundColor: FappsColors.surfaceElevated,
                              borderColor: FappsColors.borderStrong,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              scaleOnFocus: false,
                              semanticLabel: 'Imagem anterior',
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.chevron_left_rounded,
                                      size: 18, color: FappsColors.pureWhite),
                                  SizedBox(width: 4),
                                  Text(
                                    'Anterior',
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
                            const SizedBox(width: 8),
                            FappsFocusable(
                              isTv: widget.isTv,
                              onPressed: _next,
                              borderRadius: FappsRadii.brSm,
                              backgroundColor: FappsColors.sophisticatedRed,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              scaleOnFocus: false,
                              semanticLabel: 'Próxima imagem',
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Próxima',
                                    style: TextStyle(
                                      fontFamily: FappsTypography.uiFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: FappsColors.pureWhite,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(Icons.chevron_right_rounded,
                                      size: 18, color: FappsColors.pureWhite),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
