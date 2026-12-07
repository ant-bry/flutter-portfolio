import 'package:flutter/material.dart';

import '../blocs/portfolio/portfolio_selectors.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/reveal.dart';
import '../widgets/section_shell.dart';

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
            Text('What I bring', style: context.text.titleLarge),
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
      eyebrow: 'About',
      title: 'A developer who ships',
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
