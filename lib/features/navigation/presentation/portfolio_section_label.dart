import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';

/// Localised display name for each section — used by the nav bar, the drawer
/// and the section eyebrows. Kept out of the cubit so it stays plain Dart.
extension PortfolioSectionLabel on PortfolioSection {
  String label(AppLocalizations l10n) => switch (this) {
    PortfolioSection.home => l10n.navHome,
    PortfolioSection.about => l10n.navAbout,
    PortfolioSection.skills => l10n.navSkills,
    PortfolioSection.work => l10n.navWork,
    PortfolioSection.experience => l10n.navExperience,
    PortfolioSection.contact => l10n.navContact,
  };
}
