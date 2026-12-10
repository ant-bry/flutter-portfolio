// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navAbout => 'About';

  @override
  String get navSkills => 'Skills';

  @override
  String get navWork => 'Work';

  @override
  String get navExperience => 'Experience';

  @override
  String get navContact => 'Contact';

  @override
  String get navMenuTooltip => 'Menu';

  @override
  String get themeSwitchToLight => 'Light mode';

  @override
  String get themeSwitchToDark => 'Dark mode';

  @override
  String get resumeButton => 'Résumé';

  @override
  String get resumeDownload => 'Download résumé';

  @override
  String get resumeFull => 'Full résumé';

  @override
  String get heroViewWork => 'View my work';

  @override
  String get heroGetInTouch => 'Get in touch';

  @override
  String get aboutTitle => 'A developer who ships';

  @override
  String get aboutHighlightsTitle => 'What I bring';

  @override
  String get skillsTitle => 'Tools I reach for';

  @override
  String get skillsIntro =>
      'The stack I use day to day — grouped the way I actually think about a build.';

  @override
  String get projectsTitle => 'Selected projects';

  @override
  String get projectsIntro =>
      'A few things I\'ve designed, built and shipped. Each one links to the code or the store listing.';

  @override
  String get projectLinkCode => 'Code';

  @override
  String get projectLinkLive => 'Live';

  @override
  String get projectLinkCaseStudy => 'Case study';

  @override
  String get experienceTitle => 'Where I\'ve worked';

  @override
  String get experienceCurrentBadge => 'Now';

  @override
  String get contactEmailLabel => 'Email';

  @override
  String get contactPhoneLabel => 'Phone';

  @override
  String get contactEmailSubject => 'Project enquiry';

  @override
  String get contactSendEmail => 'Send me an email';

  @override
  String get contactCopyAddress => 'Copy address';

  @override
  String get contactEmailCopied => 'Email copied';

  @override
  String get contactElsewhere => 'Elsewhere';

  @override
  String footerCopyright(String year, String name, String note) {
    return '© $year $name · $note';
  }

  @override
  String get footerBackToTop => 'Back to top';

  @override
  String get loadFailedMessage => 'Could not load the portfolio content.';

  @override
  String get loadFailedOffline =>
      'Couldn\'t reach the server. Check your connection and try again.';

  @override
  String get loadFailedTimeout => 'The server is taking too long to respond.';

  @override
  String get loadFailedServer =>
      'The server ran into a problem. Please try again in a moment.';

  @override
  String get refreshFailed =>
      'Couldn\'t refresh — showing the last loaded content.';

  @override
  String get retryButton => 'Try again';

  @override
  String couldNotOpenUrl(String url) {
    return 'Could not open $url';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String notFoundMessage(String path) {
    return 'There\'s nothing at $path.';
  }

  @override
  String get notFoundBackHome => 'Back to home';
}
