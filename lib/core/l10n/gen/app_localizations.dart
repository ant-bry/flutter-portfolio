import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @navSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get navSkills;

  /// No description provided for @navWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWork;

  /// No description provided for @navExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get navExperience;

  /// No description provided for @navContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get navContact;

  /// Tooltip on the hamburger button that opens the drawer on mobile.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenuTooltip;

  /// Tooltip on the theme toggle while the dark theme is showing.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get themeSwitchToLight;

  /// Tooltip on the theme toggle while the light theme is showing.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get themeSwitchToDark;

  /// No description provided for @resumeButton.
  ///
  /// In en, this message translates to:
  /// **'Résumé'**
  String get resumeButton;

  /// No description provided for @resumeDownload.
  ///
  /// In en, this message translates to:
  /// **'Download résumé'**
  String get resumeDownload;

  /// No description provided for @resumeFull.
  ///
  /// In en, this message translates to:
  /// **'Full résumé'**
  String get resumeFull;

  /// No description provided for @heroViewWork.
  ///
  /// In en, this message translates to:
  /// **'View my work'**
  String get heroViewWork;

  /// No description provided for @heroGetInTouch.
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get heroGetInTouch;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'A developer who ships'**
  String get aboutTitle;

  /// No description provided for @aboutHighlightsTitle.
  ///
  /// In en, this message translates to:
  /// **'What I bring'**
  String get aboutHighlightsTitle;

  /// No description provided for @skillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools I reach for'**
  String get skillsTitle;

  /// No description provided for @skillsIntro.
  ///
  /// In en, this message translates to:
  /// **'The stack I use day to day — grouped the way I actually think about a build.'**
  String get skillsIntro;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Selected projects'**
  String get projectsTitle;

  /// No description provided for @projectsIntro.
  ///
  /// In en, this message translates to:
  /// **'A few things I\'ve designed, built and shipped. Each one links to the code or the store listing.'**
  String get projectsIntro;

  /// No description provided for @projectLinkCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get projectLinkCode;

  /// No description provided for @projectLinkLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get projectLinkLive;

  /// No description provided for @projectLinkCaseStudy.
  ///
  /// In en, this message translates to:
  /// **'Case study'**
  String get projectLinkCaseStudy;

  /// No description provided for @experienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where I\'ve worked'**
  String get experienceTitle;

  /// Badge on the timeline entry for the current job.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get experienceCurrentBadge;

  /// No description provided for @contactEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmailLabel;

  /// No description provided for @contactPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactPhoneLabel;

  /// Subject line pre-filled in the visitor's mail client.
  ///
  /// In en, this message translates to:
  /// **'Project enquiry'**
  String get contactEmailSubject;

  /// No description provided for @contactSendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send me an email'**
  String get contactSendEmail;

  /// No description provided for @contactCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get contactCopyAddress;

  /// No description provided for @contactEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email copied'**
  String get contactEmailCopied;

  /// No description provided for @contactElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Elsewhere'**
  String get contactElsewhere;

  /// Footer line. year is the current year, name and note come from the portfolio config.
  ///
  /// In en, this message translates to:
  /// **'© {year} {name} · {note}'**
  String footerCopyright(String year, String name, String note);

  /// No description provided for @footerBackToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get footerBackToTop;

  /// Shown when content fails to load for a reason without a more specific message.
  ///
  /// In en, this message translates to:
  /// **'Could not load the portfolio content.'**
  String get loadFailedMessage;

  /// Shown when the device is offline or the API can't be reached.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your connection and try again.'**
  String get loadFailedOffline;

  /// Shown when a request to the API times out.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond.'**
  String get loadFailedTimeout;

  /// Shown when the API answers with a 5xx error.
  ///
  /// In en, this message translates to:
  /// **'The server ran into a problem. Please try again in a moment.'**
  String get loadFailedServer;

  /// Snackbar shown when reloading fails but earlier content is still on screen.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh — showing the last loaded content.'**
  String get refreshFailed;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryButton;

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpenUrl(String url);

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing at {path}.'**
  String notFoundMessage(String path);

  /// No description provided for @notFoundBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get notFoundBackHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
