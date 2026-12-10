import 'package:flutter/widgets.dart';
import 'package:portfolio/core/l10n/gen/app_localizations.dart';

export 'package:portfolio/core/l10n/gen/app_localizations.dart';

/// `context.l10n.someKey` instead of `AppLocalizations.of(context).someKey`.
///
/// Strings live in `lib/core/l10n/arb/`. Edit the ARB file, then run
/// `flutter gen-l10n` (or just `flutter run`, which regenerates them).
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
