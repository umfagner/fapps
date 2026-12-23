import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme/fapps_tokens.dart';

/// Wrapper reutilizável para navegação por D-Pad (Android TV), teclado e hover (Windows).
/// Exibe borda de alto contraste (#E50914) + brilho sutil + leve escala no foco.
class FappsFocusable extends StatefulWidget {
  const FappsFocusable({
    super.key,
    required this.child,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
    this.isTv = false,
    this.borderRadius,
    this.backgroundColor,
    this.focusedBackgroundColor,
    this.selectedBackgroundColor,
    this.borderColor,
    this.padding = EdgeInsets.zero,
    this.scaleOnFocus = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool selected;
  final bool isTv;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final Color? focusedBackgroundColor;
  final Color? selectedBackgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final bool scaleOnFocus;
  final String? semanticLabel;

  @override
  State<FappsFocusable> createState() => _FappsFocusableState();
}

class _FappsFocusableState extends State<FappsFocusable> {
  bool _focused = false;
  bool _hovered = false;

  void _handleFocusChange(bool focused) {
    if (_focused == focused) return;
    setState(() => _focused = focused);
    if (focused) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0.35,
          duration: FappsDurations.fast,
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  void _trigger() {
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? FappsRadii.brMd;
    final enabled = widget.onPressed != null;

    final Color bg = _focused
        ? (widget.focusedBackgroundColor ?? FappsColors.surfaceElevated)
        : widget.selected
            ? (widget.selectedBackgroundColor ??
                FappsColors.sophisticatedRed.withValues(alpha: 0.14))
            : _hovered
                ? FappsColors.surfaceElevated
                : (widget.backgroundColor ?? Colors.transparent);

    final Color effectiveBorder = _focused
        ? FappsColors.sophisticatedRed
        : widget.selected
            ? FappsColors.sophisticatedRed.withValues(alpha: 0.72)
            : _hovered
                ? FappsColors.borderStrong
                : (widget.borderColor ?? Colors.transparent);

    final double borderWidth = _focused ? (widget.isTv ? 2.6 : 2.0) : 1.0;

    return Semantics(
      button: enabled,
      label: widget.semanticLabel,
      selected: widget.selected,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: _handleFocusChange,
        onFocusChange: _handleFocusChange,
        onShowHoverHighlight: (hovered) => setState(() => _hovered = hovered),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _trigger();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: enabled ? _trigger : null,
          behavior: HitTestBehavior.opaque,
          child: AnimatedScale(
            scale: (_focused && widget.scaleOnFocus) ? (widget.isTv ? 1.03 : 1.015) : 1.0,
            duration: FappsDurations.fast,
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: FappsDurations.fast,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: radius,
                border: Border.all(color: effectiveBorder, width: borderWidth),
                boxShadow: _focused
                    ? [
                        BoxShadow(
                          color: FappsColors.sophisticatedRed.withValues(
                            alpha: widget.isTv ? 0.55 : 0.36,
                          ),
                          blurRadius: widget.isTv ? 22 : 14,
                          spreadRadius: widget.isTv ? 1.5 : 0,
                        ),
                      ]
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
