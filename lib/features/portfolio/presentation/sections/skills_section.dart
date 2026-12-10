import 'package:flutter/material.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/responsive.dart';
import 'package:portfolio/core/widgets/hoverable.dart';
import 'package:portfolio/core/widgets/responsive_grid.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/navigation/presentation/portfolio_section_label.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final columns = context.responsive(mobile: 1, tablet: 2, desktop: 3);
    final groups = context.selectContent((content) => content.skillGroups);

    return SectionShell(
      index: 2,
      eyebrow: PortfolioSection.skills.label(context.l10n),
      title: context.l10n.skillsTitle,
      intro: context.l10n.skillsIntro,
      background: context.colors.surfaceContainerLowest,
      child: ResponsiveGrid(
        columns: columns,
        children: [
          for (var i = 0; i < groups.length; i++)
            Reveal(
              delay: Duration(milliseconds: 70 * (i % columns)),
              child: _SkillCard(group: groups[i]),
            ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({required this.group});

  final SkillGroup group;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Hoverable(
      builder: (context, hovered) => Panel(
        hovered: hovered,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(group.icon, size: 20, color: colors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(group.title, style: context.text.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final skill in group.skills) TagChip(skill)],
            ),
          ],
        ),
      ),
    );
  }
}
