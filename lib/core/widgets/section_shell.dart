import 'package:flutter/material.dart';

import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/responsive.dart';
import 'package:portfolio/core/widgets/reveal.dart';

/// Standard wrapper for every section: consistent vertical rhythm, a numbered
/// eyebrow, a big title and optional intro copy.
class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.index,
    required this.eyebrow,
    required this.title,
    required this.child,
    this.intro,
    this.background,
    this.trailing,
  });

  /// Rendered as `01`, `02`, ... next to the eyebrow.
  final int index;
  final String eyebrow;
  final String title;
  final String? intro;
  final Widget child;

  /// Optional band colour behind the whole section.
  final Color? background;

  /// Optional widget aligned to the right of the title on wide screens.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              index.toString().padLeft(2, '0'),
              style: context.text.labelLarge?.copyWith(
                color: colors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 12),
            Container(width: 28, height: 1.5, color: colors.primary),
            const SizedBox(width: 12),
            Text(
              eyebrow.toUpperCase(),
              style: context.text.labelLarge?.copyWith(
                letterSpacing: 1.6,
                color: colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: context.responsive(
            mobile: context.text.headlineMedium,
            desktop: context.text.displaySmall,
          ),
        ),
        if (intro != null) ...[
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(intro!, style: context.text.bodyLarge),
          ),
        ],
      ],
    );

    return Container(
      width: double.infinity,
      color: background,
      padding: EdgeInsets.symmetric(vertical: context.sectionSpacing / 2),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              child: trailing == null || !context.isDesktop
                  ? heading
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: heading),
                        const SizedBox(width: 32),
                        trailing!,
                      ],
                    ),
            ),
            SizedBox(height: context.responsive(mobile: 40, desktop: 56)),
            child,
          ],
        ),
      ),
    );
  }
}

/// Soft bordered surface used by every card on the page.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.hovered = false,
    this.radius = AppTheme.radiusMd,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Lifts the border + shadow; pass the flag from a [Hoverable].
  final bool hovered;
  final double radius;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: AppTheme.fast,
      curve: Curves.easeOut,
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: hovered
              ? colors.primary.withValues(alpha: 0.55)
              : colors.outlineVariant,
        ),
        boxShadow: [
          BoxShadow(
            color: context.isDark
                ? Colors.black.withValues(alpha: hovered ? 0.5 : 0.25)
                : colors.primary.withValues(alpha: hovered ? 0.14 : 0.05),
            blurRadius: hovered ? 28 : 16,
            offset: Offset(0, hovered ? 14 : 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Small pill for tech tags.
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = ChipTheme.of(context);
    return Container(
      padding: theme.padding,
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.fromBorderSide(
          theme.side ?? BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Text(label, style: theme.labelStyle),
    );
  }
}

/// Paints text with the brand gradient.
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) =>
          AppTheme.brandGradient(context.colors).createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}
