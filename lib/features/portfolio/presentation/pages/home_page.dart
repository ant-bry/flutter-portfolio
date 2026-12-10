import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/experience_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/hero_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/projects_section.dart';
import 'package:portfolio/features/portfolio/presentation/sections/skills_section.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/nav_bar.dart';

/// The single-page site: one scroll view, a floating nav, and section anchors.
///
/// The page owns the [ScrollController] and the section [GlobalKey]s — that's
/// render-layer state. Everything else (which section is active, whether the
/// nav should have a background, where to scroll next) lives in
/// [NavigationCubit], and the content comes from [PortfolioBloc].
///
/// The router builds it for `/` and for `/<section>`; in the latter case
/// [initialSection] is set and the page scrolls there once content has loaded.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initialSection});

  /// Section to scroll to on arrival, from a deep link like `/work`.
  final PortfolioSection? initialSection;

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
    // Content may already be loaded (e.g. the router rebuilt this page);
    // otherwise the BlocListener in build() picks this up on success.
    if (context.read<PortfolioBloc>().state.content != null) {
      _requestSection(widget.initialSection);
    }
  }

  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The address bar changed (`/work` → `/about`, or back to `/`).
    if (widget.initialSection != oldWidget.initialSection) {
      _requestSection(widget.initialSection ?? PortfolioSection.home);
    }
  }

  /// Asks the cubit to scroll to [section] after the next frame, once the
  /// section anchors have been laid out. A null [section] (plain `/`) is a
  /// no-op, since the page already starts at the top.
  void _requestSection(PortfolioSection? section) {
    if (section == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NavigationCubit>().sectionSelected(section);
    });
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
      body: MultiBlocListener(
        listeners: [
          BlocListener<NavigationCubit, NavigationState>(
            listenWhen: (previous, current) =>
                current.scrollRequest != null &&
                previous.scrollRequest != current.scrollRequest,
            listener: (context, state) async {
              // Grab the cubit before awaiting so no BuildContext crosses the
              // gap.
              final navigation = context.read<NavigationCubit>();
              await _scrollTo(state.scrollRequest!.section);
              if (mounted) navigation.scrollRequestHandled();
            },
          ),
          // Deep link: scroll once the first content arrives — not again after
          // every refresh.
          BlocListener<PortfolioBloc, PortfolioState>(
            listenWhen: (previous, current) =>
                previous.content == null && current.content != null,
            listener: (context, state) =>
                _requestSection(widget.initialSection),
          ),
          // A refresh failed but the page is still showing earlier content:
          // say so without taking the page away.
          BlocListener<PortfolioBloc, PortfolioState>(
            listenWhen: (previous, current) =>
                previous.status != PortfolioStatus.failure &&
                current.status == PortfolioStatus.failure &&
                current.content != null,
            listener: (context, state) => _showRefreshFailed(context),
          ),
        ],
        child: BlocBuilder<PortfolioBloc, PortfolioState>(
          // Only swap views when there's something different to show; the
          // page itself listens to the slices of content it renders.
          buildWhen: (previous, current) =>
              _viewFor(previous) != _viewFor(current) ||
              previous.error != current.error,
          builder: (context, state) => switch (_viewFor(state)) {
            _View.loading => const _LoadingView(),
            _View.error => _ErrorView(error: state.error),
            _View.page => _buildPage(),
          },
        ),
      ),
    );
  }

  static _View _viewFor(PortfolioState state) {
    if (state.content != null) return _View.page;
    if (state.status == PortfolioStatus.failure) return _View.error;
    return _View.loading;
  }

  /// Pull-to-refresh: reloads and keeps the spinner up until the load
  /// settles, whether it succeeds or fails.
  Future<void> _refresh() async {
    final bloc = context.read<PortfolioBloc>()..add(const PortfolioRequested());
    await bloc.stream.firstWhere(
      (state) => state.status != PortfolioStatus.loading,
      orElse: () => bloc.state,
    );
  }

  void _showRefreshFailed(BuildContext context) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.refreshFailed),
          action: SnackBarAction(
            label: l10n.retryButton,
            onPressed: () =>
                context.read<PortfolioBloc>().add(const PortfolioRequested()),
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
            // Touch devices only: pull down at the top to reload the content.
            child: RefreshIndicator(
              onRefresh: _refresh,
              // Clear of the floating nav bar.
              edgeOffset: AppTheme.navHeight,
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

enum _View { loading, error, page }

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});

  /// Picks the message: offline, timeout and server errors each get their own.
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (error) {
      NoConnectionException() => l10n.loadFailedOffline,
      RequestTimeoutException() => l10n.loadFailedTimeout,
      ServerErrorException() => l10n.loadFailedServer,
      _ => l10n.loadFailedMessage,
    };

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
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  context.read<PortfolioBloc>().add(const PortfolioRequested()),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l10n.retryButton),
            ),
          ],
        ),
      ),
    );
  }
}
