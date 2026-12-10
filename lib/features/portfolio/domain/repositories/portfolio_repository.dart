import 'package:portfolio/features/portfolio/domain/entities/entities.dart';

/// Where the site's content comes from.
///
/// The UI never touches a data source directly — it goes through a repository,
/// so the source can change without touching a single widget. Two
/// implementations live in `data/repositories/`:
///
/// * `ApiPortfolioRepository` — the portfolio-backend API (the default).
/// * `StaticPortfolioRepository` — the copy bundled into the app.
///
/// `lib/app/di/injection.dart` picks one from `AppConfig.contentSource`.
abstract interface class PortfolioRepository {
  /// Loads everything the site renders.
  ///
  /// Throws an `ApiException` (core/network) when the content can't be
  /// loaded, so callers can tell "offline" from "server error".
  Future<PortfolioContent> fetchContent();
}
