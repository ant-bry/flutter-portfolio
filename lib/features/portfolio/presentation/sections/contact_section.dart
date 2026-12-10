import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/launch.dart';
import 'package:portfolio/core/utils/responsive.dart';
import 'package:portfolio/core/widgets/hoverable.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/navigation/presentation/portfolio_section_label.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final profile = context.selectProfile();
    final socials = context.selectContent((content) => content.socials);

    return SectionShell(
      index: 5,
      eyebrow: PortfolioSection.contact.label(l10n),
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
              Text(l10n.contactEmailLabel, style: context.text.labelLarge),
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
                Text(l10n.contactPhoneLabel, style: context.text.labelLarge),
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
                      '?subject=${Uri.encodeComponent(l10n.contactEmailSubject)}',
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(l10n.contactSendEmail),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.maybeOf(context);
                      await Clipboard.setData(
                        ClipboardData(text: profile.email),
                      );
                      messenger?.showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          width: 280,
                          content: Text(l10n.contactEmailCopied),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(l10n.contactCopyAddress),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              Divider(color: colors.outlineVariant),
              const SizedBox(height: 24),
              Text(l10n.contactElsewhere, style: context.text.labelLarge),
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
              Text(
                context.l10n.footerCopyright('$year', name, note),
                style: context.text.bodySmall,
              ),
              TextButton.icon(
                onPressed: () => context
                    .read<NavigationCubit>()
                    .sectionSelected(PortfolioSection.home),
                icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                label: Text(context.l10n.footerBackToTop),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
