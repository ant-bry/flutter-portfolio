import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/navigation/navigation_cubit.dart';
import '../blocs/portfolio/portfolio_selectors.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import '../utils/responsive.dart';
import '../widgets/hoverable.dart';
import '../widgets/reveal.dart';
import '../widgets/section_shell.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = context.selectProfile();
    final socials = context.selectContent((content) => content.socials);

    return SectionShell(
      index: 5,
      eyebrow: 'Contact',
      title: profile.contactHeadline,
      intro: profile.contactBlurb,
      child: Reveal(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(context.responsive(mobile: 28, desktop: 44)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(color: colors.outlineVariant),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.primary.withValues(alpha: context.isDark ? 0.18 : 0.10),
                colors.secondary.withValues(
                  alpha: context.isDark ? 0.12 : 0.07,
                ),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email', style: context.text.labelLarge),
              const SizedBox(height: 8),
              SelectableText(
                profile.email,
                style: context.responsive(
                  mobile: context.text.titleLarge,
                  desktop: context.text.headlineSmall,
                ),
              ),
              if (profile.phone != null) ...[
                const SizedBox(height: 20),
                Text('Phone', style: context.text.labelLarge),
                const SizedBox(height: 8),
                SelectableText(profile.phone!, style: context.text.titleMedium),
              ],
              const SizedBox(height: 32),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  FilledButton.icon(
                    onPressed: () => openUrl(
                      context,
                      'mailto:${profile.email}'
                      '?subject=${Uri.encodeComponent('Project enquiry')}',
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Send me an email'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.maybeOf(context);
                      await Clipboard.setData(
                        ClipboardData(text: profile.email),
                      );
                      messenger?.showSnackBar(
                        const SnackBar(
                          behavior: SnackBarBehavior.floating,
                          width: 280,
                          content: Text('Email copied'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy address'),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              Divider(color: colors.outlineVariant),
              const SizedBox(height: 24),
              Text('Elsewhere', style: context.text.labelLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final social in socials)
                    Hoverable(
                      onTap: () => openUrl(context, social.url),
                      builder: (context, hovered) => Panel(
                        hovered: hovered,
                        radius: 100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(social.icon, size: 17),
                            const SizedBox(width: 10),
                            Text(social.label, style: context.text.labelLarge),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final year = DateTime.now().year;
    final name = context.selectContent((content) => content.profile.name);
    final note = context.selectContent((content) => content.profile.footerNote);

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: ContentWidth(
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            spacing: 20,
            children: [
              Text('© $year $name · $note', style: context.text.bodySmall),
              TextButton.icon(
                onPressed: () => context
                    .read<NavigationCubit>()
                    .sectionSelected(PortfolioSection.home),
                icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                label: const Text('Back to top'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
