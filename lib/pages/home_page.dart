import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/navigation/navigation_cubit.dart';
import '../blocs/portfolio/portfolio_bloc.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/experience_section.dart';
import '../sections/hero_section.dart';
import '../sections/projects_section.dart';
import '../sections/skills_section.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_bar.dart';
import '../widgets/reveal.dart';

/// The single-page site: one scroll view, a floating nav, and section anchors.
///
/// The page owns the [ScrollController] and the section [GlobalKey]s — that's
/// render-layer state. Everything else (which section is active, whether the
/// nav should have a background, where to scroll next) lives in
/// [NavigationCubit], and the content comes from [PortfolioBloc].
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scroll = ScrollController();

  final Map<PortfolioSection, GlobalKey> _anchors = {
    for (final section in PortfolioSection.values) section: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  /// Measures the sections and reports the result to the cubit. The active
  /// section is the last one whose top has passed under the nav bar.
  void _onScroll() {
    if (!mounted) return;

    var active = PortfolioSection.home;
    for (final section in PortfolioSection.values) {
      final anchor = _anchors[section]?.currentContext;
      if (anchor == null) continue;
      final box = anchor.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      if (box.localToGlobal(Offset.zero).dy <= AppTheme.navHeight + 40) {
        active = section;
      }
    }

    context.read<NavigationCubit>().reportPosition(
      activeSection: active,
      isScrolled: _scroll.offset > 12,
    );
  }

  Future<void> _scrollTo(PortfolioSection section) async {
    final anchor = _anchors[section]?.currentContext;
    if (anchor == null || !_scroll.hasClients) return;

    final box = anchor.findRenderObject();
    if (box is! RenderBox) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;

    final target =
        viewport.getOffsetToReveal(box, 0).offset -
        (section == PortfolioSection.home ? 0 : AppTheme.navHeight - 8);

    await _scroll.animateTo(
      target.clamp(0.0, _scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: const NavDrawer(),
      body: BlocListener<NavigationCubit, NavigationState>(
        listenWhen: (previous, current) =>
            current.scrollRequest != null &&
            previous.scrollRequest != current.scrollRequest,
        listener: (context, state) async {
          // Grab the cubit before awaiting so no BuildContext crosses the gap.
          final navigation = context.read<NavigationCubit>();
          await _scrollTo(state.scrollRequest!.section);
          if (mounted) navigation.scrollRequestHandled();
        },
        child: BlocBuilder<PortfolioBloc, PortfolioState>(
          builder: (context, state) => switch (state.status) {
            PortfolioStatus.initial ||
            PortfolioStatus.loading => const _LoadingView(),
            PortfolioStatus.failure => _ErrorView(message: state.error),
            PortfolioStatus.success => _buildPage(),
          },
        ),
      ),
    );
  }

  Widget _buildPage() {
    const sections = <PortfolioSection, Widget>{
      PortfolioSection.home: HeroSection(),
      PortfolioSection.about: AboutSection(),
      PortfolioSection.skills: SkillsSection(),
      PortfolioSection.work: ProjectsSection(),
      PortfolioSection.experience: ExperienceSection(),
      PortfolioSection.contact: ContactSection(),
    };

    return ScrollScope(
      controller: _scroll,
      child: Stack(
        children: [
          Positioned.fill(
            child: Scrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final entry in sections.entries)
                      KeyedSubtree(
                        key: _anchors[entry.key],
                        child: entry.value,
                      ),
                    const Footer(),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(top: 0, left: 0, right: 0, child: NavBar()),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  context.read<PortfolioBloc>().add(const PortfolioRequested()),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
