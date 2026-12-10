import 'package:portfolio/features/portfolio/data/sources/portfolio_config.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

/// Default implementation: reads `data/sources/portfolio_config.dart`.
class StaticPortfolioRepository implements PortfolioRepository {
  const StaticPortfolioRepository({this.delay = Duration.zero});

  /// Artificial latency, wired from `AppConfig.simulatedLoadDelay` so you can
  /// see the loading state in development. Always zero in production.
  final Duration delay;

  @override
  Future<PortfolioContent> fetchContent() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);

    return const PortfolioContent(
      profile: Profile(
        name: Portfolio.name,
        role: Portfolio.role,
        tagline: Portfolio.tagline,
        location: Portfolio.location,
        availability: Portfolio.availability,
        initials: Portfolio.initials,
        avatarUrl: Portfolio.avatarUrl,
        email: Portfolio.email,
        phone: Portfolio.phone,
        resumeUrl: Portfolio.resumeUrl,
        aboutParagraphs: Portfolio.aboutParagraphs,
        highlights: Portfolio.highlights,
        contactHeadline: Portfolio.contactHeadline,
        contactBlurb: Portfolio.contactBlurb,
        footerNote: Portfolio.footerNote,
      ),
      socials: Portfolio.socials,
      stats: Portfolio.stats,
      skillGroups: Portfolio.skillGroups,
      projects: Portfolio.projects,
      experience: Portfolio.experience,
    );
  }
}
