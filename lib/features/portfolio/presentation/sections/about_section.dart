import 'package:flutter/material.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/responsive.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/navigation/presentation/portfolio_section_label.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final paragraphs = context.selectContent(
      (content) => content.profile.aboutParagraphs,
    );
    final highlightItems = context.selectContent(
      (content) => content.profile.highlights,
    );

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final paragraph in paragraphs)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Reveal(
              child: Text(
                paragraph,
                style: context.text.bodyLarge?.copyWith(fontSize: 16.5),
              ),
            ),
          ),
      ],
    );

    final highlights = Reveal(
      delay: const Duration(milliseconds: 160),
      child: Panel(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.aboutHighlightsTitle,
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 20),
            for (final item in highlightItems)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item, style: context.text.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    return SectionShell(
      index: 1,
      eyebrow: PortfolioSection.about.label(context.l10n),
      title: context.l10n.aboutTitle,
      child: context.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: copy),
                const SizedBox(width: 56),
                Expanded(flex: 5, child: highlights),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [copy, const SizedBox(height: 24), highlights],
            ),
    );
  }
}
