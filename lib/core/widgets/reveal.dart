import 'package:flutter/material.dart';

/// Exposes the page's [ScrollController] to descendants so [Reveal] widgets
/// can tell when they've scrolled into view.
class ScrollScope extends InheritedWidget {
  const ScrollScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final ScrollController controller;

  static ScrollController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScrollScope>()?.controller;

  @override
  bool updateShouldNotify(ScrollScope oldWidget) =>
      oldWidget.controller != controller;
}

/// Fades + slides its child in the first time it enters the viewport.
///
/// No-ops (renders the child immediately) when there's no [ScrollScope] above
/// it, or when the platform asks for reduced motion.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 28,
  });

  final Widget child;

  /// Stagger multiple items by passing increasing delays.
  final Duration delay;

  /// How far the child travels upward as it fades in.
  final double offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  ScrollController? _scroll;
  bool _revealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _reveal(immediate: true);
      return;
    }

    final controller = ScrollScope.maybeOf(context);
    if (controller == _scroll) return;
    _scroll?.removeListener(_check);
    _scroll = controller;
    if (controller == null) {
      _reveal(immediate: true);
      return;
    }
    controller.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_revealed || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    // Trigger a little before the widget is fully on screen.
    if (top < MediaQuery.sizeOf(context).height * 0.92) _reveal();
  }

  void _reveal({bool immediate = false}) {
    if (_revealed) return;
    _revealed = true;
    _scroll?.removeListener(_check);
    if (immediate) {
      _controller.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fade,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: Offset(0, widget.offset * (1 - _fade.value)),
          child: child,
        ),
      ),
    );
  }
}
