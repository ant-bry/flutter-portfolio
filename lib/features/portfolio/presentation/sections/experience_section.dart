import 'package:flutter/material.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/launch.dart';
import 'package:portfolio/core/widgets/hoverable.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/navigation/presentation/portfolio_section_label.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.selectContent((content) => content.experience);
    final resumeUrl = context.selectContent(
      (content) => content.profile.resumeUrl,
    );

    return SectionShell(
      index: 4,
      eyebrow: PortfolioSection.experience.label(context.l10n),
      title: context.l10n.experienceTitle,
      background: context.colors.surfaceContainerLowest,
      trailing: OutlinedButton.icon(
        onPressed: () => openUrl(context, resumeUrl),
        icon: const Icon(Icons.download_rounded, size: 18),
        label: Text(context.l10n.resumeFull),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Reveal(
              child: _TimelineRow(
                item: items[i],
                isLast: i == items.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.item, required this.isLast});

  final ExperienceItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 26),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.current ? colors.primary : colors.surface,
                    border: Border.all(
                      color: item.current
                          ? colors.primary
                          : colors.outlineVariant,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: colors.outlineVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Hoverable(
                builder: (context, hovered) => Panel(
                  hovered: hovered,
                  padding: const EdgeInsets.all(26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(item.role, style: context.text.titleLarge),
                          if (item.current)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                context.l10n.experienceCurrentBadge,
                                style: context.text.labelSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            item.company,
                            style: context.text.titleSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text('·', style: context.text.bodySmall),
                          Text(item.period, style: context.text.bodySmall),
                          if (item.location != null) ...[
                            Text('·', style: context.text.bodySmall),
                            Text(item.location!, style: context.text.bodySmall),
                          ],
                        ],
                      ),
                      const SizedBox(height: 18),
                      for (final highlight in item.highlights)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colors.onSurface.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  highlight,
                                  style: context.text.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
