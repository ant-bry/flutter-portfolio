import 'package:flutter/material.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/utils/image_source.dart';
import 'package:portfolio/core/utils/launch.dart';
import 'package:portfolio/core/utils/responsive.dart';
import 'package:portfolio/core/widgets/hoverable.dart';
import 'package:portfolio/core/widgets/responsive_grid.dart';
import 'package:portfolio/core/widgets/reveal.dart';
import 'package:portfolio/core/widgets/section_shell.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/navigation/presentation/portfolio_section_label.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_selectors.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final featured = context.selectContent(
      (content) => content.featuredProjects,
    );
    final rest = context.selectContent((content) => content.otherProjects);

    return SectionShell(
      index: 3,
      eyebrow: PortfolioSection.work.label(context.l10n),
      title: context.l10n.projectsTitle,
      intro: context.l10n.projectsIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (featured.isNotEmpty)
            _ProjectGrid(
              projects: featured,
              columns: context.responsive(mobile: 1, tablet: 1, desktop: 2),
              coverAspect: 16 / 9,
            ),
          if (featured.isNotEmpty && rest.isNotEmpty)
            const SizedBox(height: 20),
          if (rest.isNotEmpty)
            _ProjectGrid(
              projects: rest,
              columns: context.responsive(mobile: 1, tablet: 2, desktop: 3),
              coverAspect: 16 / 10,
            ),
        ],
      ),
    );
  }
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({
    required this.projects,
    required this.columns,
    required this.coverAspect,
  });

  final List<Project> projects;
  final int columns;
  final double coverAspect;

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      columns: columns,
      children: [
        for (var i = 0; i < projects.length; i++)
          Reveal(
            delay: Duration(milliseconds: 80 * (i % columns)),
            child: ProjectCard(project: projects[i], coverAspect: coverAspect),
          ),
      ],
    );
  }
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    this.coverAspect = 16 / 10,
  });

  final Project project;
  final double coverAspect;

  String? get _primaryUrl =>
      project.liveUrl ?? project.caseStudyUrl ?? project.repoUrl;

  @override
  Widget build(BuildContext context) {
    final url = _primaryUrl;

    return Hoverable(
      onTap: url == null ? null : () => openUrl(context, url),
      builder: (context, hovered) => Panel(
        hovered: hovered,
        clip: true,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: coverAspect,
              child: AnimatedScale(
                duration: AppTheme.medium,
                curve: Curves.easeOut,
                scale: hovered ? 1.04 : 1,
                child: _Cover(project: project),
              ),
            ),
            // Expanded so the link row sits on the card's bottom edge, which
            // keeps a row of cards visually aligned.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.title,
                                style: context.text.titleLarge,
                              ),
                              if (project.subtitle != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  project.subtitle!,
                                  style: context.text.bodySmall?.copyWith(
                                    color: context.colors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (url != null)
                          AnimatedSlide(
                            duration: AppTheme.fast,
                            offset: hovered
                                ? const Offset(0.12, -0.12)
                                : Offset.zero,
                            child: Icon(
                              Icons.arrow_outward_rounded,
                              size: 20,
                              color: context.colors.onSurface.withValues(
                                alpha: hovered ? 1 : 0.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(project.summary, style: context.text.bodyMedium),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final tag in project.tags) TagChip(tag)],
                    ),
                    const Spacer(),
                    if (project.repoUrl != null ||
                        project.liveUrl != null ||
                        project.caseStudyUrl != null) ...[
                      const SizedBox(height: 10),
                      const Divider(height: 22),
                      Wrap(
                        spacing: 4,
                        children: [
                          if (project.repoUrl != null)
                            _CardLink(
                              icon: Icons.code_rounded,
                              label: context.l10n.projectLinkCode,
                              url: project.repoUrl!,
                            ),
                          if (project.liveUrl != null)
                            _CardLink(
                              icon: Icons.open_in_new_rounded,
                              label: context.l10n.projectLinkLive,
                              url: project.liveUrl!,
                            ),
                          if (project.caseStudyUrl != null)
                            _CardLink(
                              icon: Icons.article_outlined,
                              label: context.l10n.projectLinkCaseStudy,
                              url: project.caseStudyUrl!,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardLink extends StatelessWidget {
  const _CardLink({required this.icon, required this.label, required this.url});

  final IconData icon;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => openUrl(context, url),
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        foregroundColor: context.colors.onSurface.withValues(alpha: 0.75),
      ),
    );
  }
}

/// Screenshot when [Project.imageUrl] is set; a generated gradient otherwise
/// so the grid still looks finished before you have real artwork. The gradient
/// also stands in while the screenshot loads, and if it fails to.
class _Cover extends StatelessWidget {
  const _Cover({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final source = project.imageUrl;
    if (source == null) return _GeneratedCover(project: project);

    return Image(
      image: imageProviderFor(source),
      fit: BoxFit.cover,
      semanticLabel: project.title,
      frameBuilder: (context, child, frame, loadedSynchronously) =>
          loadedSynchronously || frame != null
          ? child
          : _GeneratedCover(project: project),
      errorBuilder: (context, error, stackTrace) =>
          _GeneratedCover(project: project),
    );
  }
}

class _GeneratedCover extends StatelessWidget {
  const _GeneratedCover({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final accent = project.accent ?? context.colors.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, Colors.black, context.isDark ? 0.45 : 0.0)!,
            Color.lerp(accent, context.colors.secondary, 0.55)!,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -40,
            bottom: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -30,
            top: -50,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Center(
            child: Text(
              project.title.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: 88,
                fontWeight: FontWeight.w800,
                letterSpacing: -4,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
