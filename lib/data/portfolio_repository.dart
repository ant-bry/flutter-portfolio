import '../config/portfolio_config.dart';
import '../models/models.dart';

/// Where the site's content comes from.
///
/// The UI never touches [Portfolio] directly — it goes through a repository so
/// you can swap the static config for a CMS, Firestore or a REST API without
/// changing a single widget. Implement this interface, provide your version in
/// `app.dart`, and everything downstream keeps working.
abstract interface class PortfolioRepository {
  Future<PortfolioContent> fetchContent();
}

/// Default implementation: reads `lib/config/portfolio_config.dart`.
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
        avatarAsset: Portfolio.avatarAsset,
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
