import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/launch.dart';
import 'package:portfolio/core/utils/responsive.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/code_card.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;

    return Stack(
      children: [
        const Positioned.fill(child: _HeroGlow()),
        Padding(
          padding: EdgeInsets.only(
            top:
                AppTheme.navHeight +
                context.responsive(mobile: 48, desktop: 72),
            bottom: context.sectionSpacing / 2,
          ),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDesktop)
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 6, child: _Intro()),
                      SizedBox(width: 56),
                      Expanded(
                        flex: 5,
                        child: Reveal(
                          delay: Duration(milliseconds: 220),
                          child: CodeCard(),
                        ),
                      ),
                    ],
                  )
                else ...[
                  const _Intro(),
                  const SizedBox(height: 48),
                  const Reveal(
                    delay: Duration(milliseconds: 200),
                    child: CodeCard(),
                  ),
                ],
                SizedBox(height: context.responsive(mobile: 56, desktop: 88)),
                const Reveal(
                  delay: Duration(milliseconds: 320),
                  child: SizedBox(width: double.infinity, child: _StatsStrip()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = context.selectProfile();
    final socials = context.selectContent((content) => content.socials);
    final navigation = context.read<NavigationCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(child: _AvailabilityPill()),
        const SizedBox(height: 28),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: Text(
            profile.name,
            style: context.responsive(
              mobile: context.text.displaySmall,
              tablet: context.text.displayMedium,
              desktop: context.text.displayLarge,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Reveal(
          delay: const Duration(milliseconds: 140),
          child: GradientText(
            profile.role,
            style: context.responsive(
              mobile: context.text.headlineSmall,
              desktop: context.text.headlineMedium,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Reveal(
          delay: const Duration(milliseconds: 200),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Text(
              profile.tagline,
              style: context.text.bodyLarge?.copyWith(fontSize: 17),
            ),
          ),
        ),
        const SizedBox(height: 36),
        Reveal(
          delay: const Duration(milliseconds: 260),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () =>
                    navigation.sectionSelected(PortfolioSection.work),
                icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                label: Text(context.l10n.heroViewWork),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    navigation.sectionSelected(PortfolioSection.contact),
                icon: const Icon(Icons.mail_outline_rounded, size: 18),
                label: Text(context.l10n.heroGetInTouch),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Reveal(
          delay: const Duration(milliseconds: 320),
          child: Row(
            children: [
              for (final social in socials) ...[
                Tooltip(
                  message: social.label,
                  child: IconButton(
                    onPressed: () => openUrl(context, social.url),
                    icon: Icon(social.icon, size: 20),
                    color: colors.onSurface.withValues(alpha: 0.7),
                    hoverColor: colors.primary.withValues(alpha: 0.1),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AvailabilityPill extends StatelessWidget {
  const _AvailabilityPill();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final availability = context.selectContent(
      (content) => content.profile.availability,
    );
    final location = context.selectContent(
      (content) => content.profile.location,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF34D399),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            availability,
            style: context.text.labelLarge?.copyWith(fontSize: 13),
          ),
          const SizedBox(width: 10),
          Container(width: 1, height: 12, color: colors.outlineVariant),
          const SizedBox(width: 10),
          Text(
            location,
            style: context.text.labelLarge?.copyWith(
              fontSize: 13,
              color: colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final stats = context.selectContent((content) => content.stats);

    return Panel(
      padding: EdgeInsets.symmetric(
        horizontal: context.responsive(mobile: 20, desktop: 32),
        vertical: 28,
      ),
      child: Wrap(
        spacing: 48,
        runSpacing: 28,
        alignment: WrapAlignment.spaceBetween,
        children: [
          for (final Stat stat in stats)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stat.value,
                  style: context.text.headlineMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(stat.label, style: context.text.bodyMedium),
              ],
            ),
        ],
      ),
    );
  }
}

/// Decorative blurred colour blobs behind the hero.
class _HeroGlow extends StatelessWidget {
  const _HeroGlow();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strength = context.isDark ? 0.30 : 0.18;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -160,
            right: -120,
            child: _Blob(
              color: colors.primary.withValues(alpha: strength),
              size: 460,
            ),
          ),
          Positioned(
            top: 220,
            left: -180,
            child: _Blob(
              color: colors.secondary.withValues(alpha: strength * 0.8),
              size: 380,
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
