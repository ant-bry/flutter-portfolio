import 'package:flutter/material.dart';

import 'package:portfolio/core/theme/app_theme.dart';

/// Rebuilds [builder] with the current hover state and shows a pointer cursor.
/// Desktop/web nicety that degrades to a no-op on touch devices.
class Hoverable extends StatefulWidget {
  const Hoverable({
    super.key,
    required this.builder,
    this.onTap,
    this.cursor = SystemMouseCursors.click,
  });

  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;
  final MouseCursor cursor;

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null ? MouseCursor.defer : widget.cursor,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _hovered && widget.onTap != null ? 1.01 : 1,
          duration: AppTheme.fast,
          child: widget.builder(context, _hovered),
        ),
      ),
    );
  }
}
