# Flutter Developer Portfolio

A single-page portfolio template built with Flutter. Runs on web, macOS, Windows,
Linux, iOS and Android from the same codebase — but it's designed as a website
first.

## What's in the box

- **One config file for all content.** Name, role, projects, jobs, skills and
  links live in `lib/config/portfolio_config.dart`. You shouldn't need to touch
  widget code to make this yours.
- **bloc state management** — content, theme and navigation each own their
  state, behind a repository you can point at a real backend.
- **Two environments** — `development` for building and testing, `production`
  for the stores and the live site.
- **Sections:** hero with a code-window visual and a stats strip, about,
  skills grid, project grid, experience timeline, contact card, footer.
- **Responsive** across three breakpoints (mobile / tablet / desktop) with a
  drawer nav on small screens.
- **Light + dark themes** from a single seed colour, with a toggle in the nav
  that starts on the visitor's system setting.
- **Scroll-spy navigation** — the active section underlines itself, and nav
  clicks animate to the right offset.
- **Reveal-on-scroll animations** that respect "reduce motion".
- **No image assets required.** Project covers fall back to generated gradients
  and the avatar falls back to your initials, so it looks finished before you
  have artwork.

## Make it yours

1. **Content** — open `lib/config/portfolio_config.dart` and work top to bottom.
   Every placeholder is marked `TODO`. Delete the sample projects and jobs; the
   layouts adapt to however many you keep.
2. **Colour** — change `AppTheme.seed` (and optionally `accent`) in
   `lib/theme/app_theme.dart`. Buttons, chips, gradients and covers follow.
3. **Type** — the theme uses the platform default font. For something custom,
   either add a font to `pubspec.yaml` and set `fontFamily` in `AppTheme._base`,
   or add [`google_fonts`](https://pub.dev/packages/google_fonts) and wrap the
   text theme in `AppTheme._text`.
4. **Images** — drop files in `assets/images/` and point at them from the config
   (`Portfolio.avatarAsset`, `Project.imageAsset`). The folder is already
   registered in `pubspec.yaml`.
5. **Metadata** — update `web/index.html` (title, description, Open Graph tags
   for link previews) and `web/manifest.json`. Replace the icons in
   `web/icons/` and `web/favicon.png`.
   Also set your real bundle id: `applicationId` in
   `android/app/build.gradle.kts` and `PRODUCT_BUNDLE_IDENTIFIER` in Xcode —
   both still say `com.example.portfolio`.
6. **The code snippet** in the hero is `CodeCard._source` in
   `lib/widgets/code_card.dart` — swap it for whatever you'd rather show off.

## Environments

Two of them, and everything that differs lives in `lib/config/app_config.dart`:

| | Development | Production |
|---|---|---|
| Entry point | `lib/main_development.dart` | `lib/main_production.dart` |
| Android flavor | `development` (id `…portfolio.dev`, name "Portfolio Dev") | `production` |
| Bloc transition logging | on | off |
| Crash reporting / analytics hooks | off | on |
| On-screen `DEV` badge | shown | hidden |
| Simulated load delay | configurable | none |

Both entry points call the same `bootstrap()` (`lib/bootstrap.dart`), which
installs the bloc observer, wires `FlutterError.onError` and
`PlatformDispatcher.instance.onError`, and starts the app. The only difference
between them is the `AppConfig` they pass in.

Read the config anywhere with `context.read<AppConfig>()` — it's provided above
`MaterialApp`. **Add a field to `AppConfig` instead of scattering `kDebugMode`
checks**, so "what changes per environment" stays answerable in one file.

`lib/main.dart` still exists for a bare `flutter run` (and your IDE's play
button): it resolves the environment from `--dart-define=ENV=development|production`,
defaulting to development.

### Running

```bash
make dev            # development, default device
make dev-web        # development in Chrome
make dev-android    # development on Android (passes --flavor development)
make check          # format + analyze + test before you push
```

Or without make:

```bash
flutter run -t lib/main_development.dart
flutter run -t lib/main_development.dart --flavor development   # Android
```

Run configurations for Android Studio / IntelliJ (`.run/`) and VS Code
(`.vscode/launch.json`) are checked in, so both IDEs show Development and
Production entries in their run dropdown.

### Building for release

```bash
make web            # website        → build/web
make appbundle      # Play Store     → build/app/outputs/bundle/productionRelease
make apk            # direct install → build/app/outputs/flutter-apk
make ipa            # App Store      → build/ios/ipa
make macos          # macOS app      → build/macos/Build/Products/Release
```

Each is the plain Flutter command with the production target attached, e.g.:

```bash
flutter build appbundle --release --flavor production -t lib/main_production.dart
flutter build web --release -t lib/main_production.dart --base-href /
```

For a GitHub Pages **project** site, pass the repo name:
`make web BASE_HREF=/your-repo-name/`.

### Platform notes

- **Android** has real product flavors, so development and production install
  side by side (`com.example.portfolio.dev` and `com.example.portfolio`) with
  different names on the home screen. Because flavors exist, every Android build
  must name one — `flutter run` with no `--flavor` will fail on Android. Use
  `make dev-android` or the "Development (Android)" run configuration. (Don't
  want that? Delete the `productFlavors` block in
  `android/app/build.gradle.kts` and the `--flavor` flags.)
- **iOS, macOS, web and desktop** select the environment through the entry
  point alone — no flavor flag, one bundle id. Store builds work as-is.
  If you also want separate iOS bundle ids so both can be installed at once,
  that needs Xcode schemes, which can't be scripted safely:
  1. Xcode → *Product ▸ Scheme ▸ Manage Schemes* → duplicate `Runner` into
     `development` and `production`.
  2. *Project ▸ Info ▸ Configurations* → duplicate each of Debug/Profile/Release
     into `Debug-development`, `Debug-production`, and so on.
  3. Give the development configurations a `PRODUCT_BUNDLE_IDENTIFIER` of
     `com.example.portfolio.dev` and a display name of "Portfolio Dev".
  4. Point each scheme at its configurations. `flutter run --flavor development`
     then works on iOS too.

## State management

The app uses [bloc](https://bloclibrary.dev). Three pieces of state, each owned
by exactly one bloc, and no state passed down through constructors:

| | Type | Owns |
|---|---|---|
| `PortfolioBloc` | Bloc | Loading the content: `initial → loading → success/failure`, with retry |
| `ThemeCubit` | Cubit | Light / dark / system |
| `NavigationCubit` | Cubit | Active section, whether the page has scrolled, scroll requests |

`PortfolioBloc` is a full bloc because loading is an event that can fail and is
worth an audit trail; the other two are cubits because they're direct UI intents.

Content flows **config → repository → bloc → widgets**:

```
lib/config/portfolio_config.dart     your data
        ↓
lib/data/portfolio_repository.dart   PortfolioRepository (interface)
        ↓                            StaticPortfolioRepository (reads the config)
lib/blocs/portfolio/                 PortfolioBloc
        ↓
sections read one slice each         context.selectContent((c) => c.projects)
```

No widget imports the config directly. To load your content from a CMS,
Firestore or a REST API instead, implement `PortfolioRepository` and pass it in:

```dart
runApp(const PortfolioApp(repository: MyApiPortfolioRepository()));
```

Nothing else changes — the loading spinner, error view and retry button already
exist.

Two conventions worth knowing:

- **Widgets read their own state.** The nav bar pulls the active section from
  `NavigationCubit` itself rather than taking it as a parameter, so adding a
  section means touching `PortfolioSection` and `HomePage` only.
- **Geometry stays in the widget layer.** `HomePage` owns the `ScrollController`
  and measures where sections are, then reports to `NavigationCubit`. Scroll
  requests travel back the other way through a `BlocListener`.

`AppBlocObserver` (`lib/bloc_observer.dart`) logs every transition in debug
builds — useful while you're wiring things up.

## Structure

```
lib/
├── main.dart                  default entry point (ENV via --dart-define)
├── main_development.dart      development entry point
├── main_production.dart       production entry point
├── bootstrap.dart             shared startup: observer, error handling, runApp
├── config/app_config.dart     ← what differs per environment
├── app.dart                   providers, MaterialApp, theme mode, text-scale clamp
├── bloc_observer.dart         bloc transition logging (development only)
├── config/portfolio_config.dart   ← all your content
├── data/portfolio_repository.dart swap point for a CMS / API
├── blocs/
│   ├── portfolio/             content loading (bloc + event + state + selectors)
│   ├── theme/                 ThemeCubit
│   └── navigation/            NavigationCubit, PortfolioSection
├── models/models.dart         Profile, Project, ExperienceItem, SkillGroup, ...
├── theme/app_theme.dart       colours, type, component themes, tokens
├── pages/home_page.dart       scroll controller, section anchors, scroll-spy
├── sections/                  hero, about, skills, projects, experience, contact
├── widgets/                   nav bar, cards, grid, reveal, shared primitives
└── utils/                     responsive helpers, url launching
```

## Tests

```bash
flutter pub get
make check          # dart format + flutter analyze + flutter test
```

Tests live in `test/blocs/` (one file per bloc, using `bloc_test`),
`test/config/` (environment config and the DEV badge) and
`test/widget_test.dart` (load → render, failure → retry, theme toggle, nav
scroll). `test/helpers/fake_repositories.dart` has fakes for the success and
failure paths.

## Deploy

`make web` produces a static site in `build/web/` — drag it into Netlify, or
use `firebase deploy`, `gh-pages`, Cloudflare Pages, S3, anything. For a
sub-path (GitHub Pages project sites) build with
`make web BASE_HREF=/your-repo-name/`.

Store builds are `make appbundle` and `make ipa`; see
[Building for release](#building-for-release) for the full list and the plain
Flutter commands behind them.

## Left for you

Deliberately not included, since they depend on choices you'll want to make:
a contact form backend, analytics, a blog/routing setup, and real project
screenshots. Persisting the theme choice between visits is a small one —
swap `ThemeCubit` for a `HydratedCubit` and the API stays identical.
