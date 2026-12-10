import 'package:flutter/widgets.dart';

import 'package:portfolio/core/theme/app_theme.dart';

enum ScreenSize { mobile, tablet, desktop }

abstract final class Breakpoints {
  static const double tablet = 760;
  static const double desktop = 1100;
}

extension ResponsiveX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  ScreenSize get screen {
    final w = screenWidth;
    if (w >= Breakpoints.desktop) return ScreenSize.desktop;
    if (w >= Breakpoints.tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }

  bool get isMobile => screen == ScreenSize.mobile;
  bool get isTablet => screen == ScreenSize.tablet;
  bool get isDesktop => screen == ScreenSize.desktop;

  /// Pick a value per breakpoint; [tablet] falls back to [mobile].
  T responsive<T>({required T mobile, T? tablet, required T desktop}) =>
      switch (screen) {
        ScreenSize.mobile => mobile,
        ScreenSize.tablet => tablet ?? mobile,
        ScreenSize.desktop => desktop,
      };

  /// Horizontal gutters for every section.
  EdgeInsets get gutter => EdgeInsets.symmetric(
    horizontal: responsive(mobile: 20.0, tablet: 40.0, desktop: 64.0),
  );

  /// Vertical rhythm between sections.
  double get sectionSpacing => responsive(mobile: 72, tablet: 96, desktop: 128);
}

/// Centres its child and caps it at [AppTheme.maxContentWidth].
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth});

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.gutter,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth ?? AppTheme.maxContentWidth,
          ),
          child: child,
        ),
      ),
    );
  }
}
