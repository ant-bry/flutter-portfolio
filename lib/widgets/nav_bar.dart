import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/navigation/navigation_cubit.dart';
import '../blocs/portfolio/portfolio_selectors.dart';
import '../blocs/theme/theme_cubit.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import '../utils/responsive.dart';

/// Floating top navigation. Reads its own state from [NavigationCubit] and
/// [ThemeCubit], so nothing has to be threaded down from the page.
class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = !context.isDesktop;
    final scrolled = context.select(
      (NavigationCubit cubit) => cubit.state.isScrolled,
    );

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: scrolled ? 18 : 0,
          sigmaY: scrolled ? 18 : 0,
        ),
        child: AnimatedContainer(
          duration: AppTheme.medium,
          height: AppTheme.navHeight,
          decoration: BoxDecoration(
            color: scrolled
                ? colors.surface.withValues(alpha: 0.72)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: scrolled ? colors.outlineVariant : Colors.transparent,
              ),
            ),
          ),
          child: ContentWidth(
            child: Row(
              children: [
                // Flexible so a long name ellipsises instead of overflowing
                // the row on narrower desktop windows.
                const Flexible(child: _Wordmark()),
                const Spacer(),
                if (!compact) ...[
                  for (final section in PortfolioSection.values)
                    _NavLink(section: section),
                  const SizedBox(width: 12),
                ],
                const _ThemeToggle(),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  const _ResumeButton(),
                ] else ...[
                  const SizedBox(width: 4),
                  Builder(
                    builder: (context) => _IconAction(
                      tooltip: 'Menu',
                      icon: Icons.menu_rounded,
                      onTap: Scaffold.of(context).openEndDrawer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final name = context.selectContent((content) => content.profile.name);
    final initials = context.selectContent(
      (content) => content.profile.initials,
    );

    return InkWell(
      onTap: () => context.read<NavigationCubit>().sectionSelected(
        PortfolioSection.home,
      ),
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppTheme.brandGradient(context.colors),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                initials.characters.first,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return _IconAction(
      tooltip: isDark ? 'Light mode' : 'Dark mode',
      icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      onTap: () =>
          context.read<ThemeCubit>().toggle(Theme.of(context).brightness),
    );
  }
}

class _ResumeButton extends StatelessWidget {
  const _ResumeButton();

  @override
  Widget build(BuildContext context) {
    final resumeUrl = context.selectContent(
      (content) => content.profile.resumeUrl,
    );
    return FilledButton(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      onPressed: () => openUrl(context, resumeUrl),
      child: const Text('Résumé'),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.section});

  final PortfolioSection section;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = context.select(
      (NavigationCubit cubit) => cubit.state.activeSection == widget.section,
    );
    final highlighted = active || _hovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () =>
            context.read<NavigationCubit>().sectionSelected(widget.section),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedDefaultTextStyle(
                duration: AppTheme.fast,
                style: (context.text.labelLarge ?? const TextStyle()).copyWith(
                  fontSize: 14.5,
                  color: highlighted
                      ? colors.onSurface
                      : colors.onSurface.withValues(alpha: 0.62),
                ),
                child: Text(widget.section.label),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: AppTheme.fast,
                height: 2,
                width: active ? 18 : 0,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          foregroundColor: context.colors.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            side: BorderSide(color: context.colors.outlineVariant),
          ),
        ),
      ),
    );
  }
}

/// Mobile navigation drawer.
class NavDrawer extends StatelessWidget {
  const NavDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = context.selectProfile();
    final activeSection = context.select(
      (NavigationCubit cubit) => cubit.state.activeSection,
    );

    return Drawer(
      backgroundColor: colors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(profile.name, style: context.text.titleLarge),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            for (final section in PortfolioSection.values)
              ListTile(
                title: Text(section.label),
                selected: section == activeSection,
                selectedColor: colors.primary,
                trailing: const Icon(Icons.arrow_outward_rounded, size: 16),
                onTap: () {
                  Navigator.of(context).pop();
                  context.read<NavigationCubit>().sectionSelected(section);
                },
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openUrl(context, profile.resumeUrl),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Download résumé'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
