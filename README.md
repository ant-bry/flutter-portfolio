# Flutter Developer Portfolio

A single-page portfolio template built with Flutter. Runs on web, macOS, Windows,
Linux, iOS and Android from the same codebase — but it's designed as a website
first.

## What's in the box

- **Content from an API.** Name, role, projects, jobs, skills and links come
  from [portfolio-backend](../portfolio-backend) (`GET /api/portfolio`) and are
  edited in its admin dashboard — no rebuild to change a word. Fetched with
  [Dio](https://pub.dev/packages/dio): timeouts, automatic retries, typed
  errors. A bundled copy in
  `lib/features/portfolio/data/sources/portfolio_config.dart` runs the app with
  no backend at all.
- **Feature-first architecture**: `app/` (composition), `core/` (shared
  infrastructure) and `features/<name>/{data,domain,presentation}`.
- **bloc state management** — content, theme and navigation each own their
  state, behind a repository you can point at a real backend.
- **go_router** with deep links to each section (`/#/work`, `/#/contact`) and
  a not-found page.
- **Localization** via Flutter's `gen-l10n`: every UI string is in an ARB file,
  so adding a language means adding one file.
- **get_it** as the single composition root for services and repositories.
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

1. **Content** — run portfolio-backend (`npm run dev` there) and edit everything
   in its dashboard at http://localhost:5173. Delete the sample projects and
   jobs; the layouts adapt to however many you keep. (Working without the
   backend? `make dev-bundled` uses
   `lib/features/portfolio/data/sources/portfolio_config.dart` instead.)
2. **Colour** — change `AppTheme.seed` (and optionally `accent`) in
   `lib/core/theme/app_theme.dart`. Buttons, chips, gradients and covers follow.
3. **Type** — the theme uses the platform default font. For something custom,
   either add a font to `pubspec.yaml` and set `fontFamily` in `AppTheme._base`,
   or add [`google_fonts`](https://pub.dev/packages/google_fonts) and wrap the
   text theme in `AppTheme._text`.
4. **Images** — the avatar and project image fields (`avatarUrl`, `imageUrl`)
   take either an `https://` URL or a bundled path like
   `assets/images/avatar.jpg` (drop the file in `assets/images/`, which is
   already registered in `pubspec.yaml`). On the web, images hosted elsewhere
   need CORS enabled on their host.
5. **Metadata** — update `web/index.html` (title, description, Open Graph tags
   for link previews) and `web/manifest.json`. Replace the icons in
   `web/icons/` and `web/favicon.png`.
   Also set your real bundle id: `applicationId` in
   `android/app/build.gradle.kts` and `PRODUCT_BUNDLE_IDENTIFIER` in Xcode —
   both still say `com.example.portfolio`.
6. **The code snippet** in the hero is `CodeCard._source` in
   `lib/features/portfolio/presentation/widgets/code_card.dart` — swap it for
   whatever you'd rather show off.
7. **UI copy** (nav labels, section titles, button text) lives in
   `lib/core/l10n/arb/app_en.arb`, not in the widgets. Your *content* (name,
   projects, jobs) lives in the API.

## Environments

Two of them, and everything that differs lives in `lib/core/config/app_config.dart`:

| | Development | Production |
|---|---|---|
| Entry point | `lib/main_development.dart` | `lib/main_production.dart` |
| Android flavor | `development` (id `…portfolio.dev`, name "Portfolio Dev") | `production` |
| API base URL | `http://localhost:3000` | `API_BASE_URL` at build time |
| Bloc transition logging | on | off |
| API request logging | on | off |
| Crash reporting / analytics hooks | off | on |
| On-screen `DEV` badge | shown | hidden |
| Simulated load delay (bundled content) | configurable | none |

Two `--dart-define`s apply to both:

| Define | Effect |
|---|---|
| `API_BASE_URL=https://api.yourname.dev` | Where the API lives (no trailing `/api`) |
| `BUNDLED_CONTENT=true` | Skip the API and use the copy in `portfolio_config.dart` |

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

Start the API first — in `../portfolio-backend`, `npm run dev` serves it on
:3000 — then:

```bash
make dev            # development, default device
make dev-web        # development in Chrome
make dev-android    # development on Android (passes --flavor development)
make dev-bundled    # no backend needed: bundled content
make check          # format + analyze + test before you push
```

On the **Android emulator**, `localhost` is rewritten to `10.0.2.2` (the host
machine) automatically. On a **physical phone**, point at your computer's LAN
address: `make dev API_BASE_URL=http://192.168.1.20:3000`.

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

**Production builds need your API's address**, or they'll call the placeholder
`https://api.example.com`:

```bash
make web API_BASE_URL=https://api.yourname.dev
make appbundle API_BASE_URL=https://api.yourname.dev
```

For a GitHub Pages **project** site, also pass the repo name:
`make web BASE_HREF=/your-repo-name/ API_BASE_URL=…`.

### Platform notes

- **Network access** is enabled everywhere the API needs it: the `INTERNET`
  permission in Android's main manifest, cleartext `http://` in Android *debug*
  builds only (for the local API), and the outgoing-connections entitlement on
  macOS. iOS allows `http://localhost` without changes; release builds expect an
  `https://` API.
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
| `PortfolioBloc` | Bloc | Loading the content: `initial → loading → success/failure`, with retry and refresh |
| `ThemeCubit` | Cubit | Light / dark / system |
| `NavigationCubit` | Cubit | Active section, whether the page has scrolled, scroll requests |

`PortfolioBloc` is a full bloc because loading is an event that can fail and is
worth an audit trail; the other two are cubits because they're direct UI intents.

Content flows **API → data source → repository → bloc → widgets**:

```
GET /api/portfolio                                             portfolio-backend
        ↓      Dio (core/network): timeouts, retries, logging
features/portfolio/data/sources/portfolio_remote_data_source.dart
        ↓      JSON → PortfolioContentModel (data/models), errors → ApiException
features/portfolio/data/repositories/api_portfolio_repository.dart
        ↓      models → entities: icon names → IconData, "#5B6CFF" → Color
features/portfolio/domain/repositories/portfolio_repository.dart
        ↓      PortfolioRepository (interface)
features/portfolio/presentation/bloc/                          PortfolioBloc
        ↓
sections read one slice each        context.selectContent((c) => c.projects)
```

With `BUNDLED_CONTENT=true`, `StaticPortfolioRepository` replaces the top three
steps by reading `portfolio_config.dart`. Nothing below the interface can tell
the difference.

**Fetching rules** (`PortfolioBloc` and `HomePage`):

- **First load** shows a spinner. If it fails, the error view says *why* —
  offline, timed out, or a server error — with a retry button.
- **Refreshing** (pull down on touch devices) keeps the current content on
  screen. If the refresh fails, the page stays and a snackbar offers a retry.
- **One request at a time.** A request that arrives while one is in flight
  (a double-tapped retry) is dropped (`bloc_concurrency`'s `droppable()`).
- **Deep links** scroll once, when content first arrives — not after every
  refresh.

Two conventions worth knowing:

- **Widgets read their own state.** The nav bar pulls the active section from
  `NavigationCubit` itself rather than taking it as a parameter, so adding a
  section means touching `PortfolioSection`, its label (and ARB string), and
  `HomePage` only.
- **Geometry stays in the widget layer.** `HomePage` owns the `ScrollController`
  and measures where sections are, then reports to `NavigationCubit`. Scroll
  requests travel back the other way through a `BlocListener`.

`AppBlocObserver` (`lib/app/bloc_observer.dart`) logs every transition in
development, and errors in every environment. `PortfolioBloc` reports load
failures through `addError`, so they reach the observer too.

## Networking

`lib/core/network/` holds the HTTP layer every remote data source shares:

| File | What it does |
|---|---|
| `api_client.dart` | `createApiClient()` builds the single `Dio`: base URL, 10 s connect / 15 s receive timeouts, `Accept: application/json`, interceptors. `ApiEndpoints` holds the paths. |
| `interceptors/retry_interceptor.dart` | Retries **GET/HEAD only** on connection errors, timeouts and 502/503/504 — after 400 ms, then 1.2 s. Never retries 4xx, a plain 500, or a write. |
| `interceptors/logging_interceptor.dart` | `→ GET …` / `← 200 … (38 ms)` per request in development (`AppConfig.enableNetworkLogging`). No bodies or headers. |
| `api_exception.dart` | The sealed `ApiException` family — `NoConnectionException`, `RequestTimeoutException`, `ServerErrorException`, `ClientErrorException`, `InvalidResponseException`, … — and `guardApiCall()`, which converts every `DioException` and malformed payload into one. Nothing above the data layer imports Dio. |

Responses are decoded by hand-written models in
`features/portfolio/data/models/`, through a strict `Json` reader that names the
offending field (`"title" should be String, got int`) instead of failing with a
bare cast error.

To call another endpoint: add its path to `ApiEndpoints`, add a method to a
data source that wraps the call in `guardApiCall`, and map the result in the
repository. The retries, timeouts, logging and error handling come along
automatically.

## Architecture

Feature-first, with three layers inside each feature:

| Layer | Holds | May import |
|---|---|---|
| `domain/` | Entities and repository **interfaces**. No Flutter widgets, no I/O. | nothing outside `domain/` |
| `data/` | Repository **implementations** and data sources (config, API, DB). | `domain/` |
| `presentation/` | Blocs/cubits, pages, sections, widgets. | `domain/`, never `data/` directly |

`core/` holds what every feature shares (config, theme, l10n, utils, generic
widgets) and imports no feature. `app/` is the composition layer: it is
the only place that knows about every feature at once (router, DI, the root
widget).

To add a feature, e.g. a blog:

```
lib/features/blog/
├── data/repositories/markdown_blog_repository.dart
├── domain/
│   ├── entities/post.dart
│   └── repositories/blog_repository.dart
└── presentation/
    ├── bloc/blog_bloc.dart
    └── pages/blog_page.dart, post_page.dart
```

then register the repository in `app/di/injection.dart`, add the routes in
`app/router/app_router.dart`, and add any new strings to `app_en.arb`.

Imports are always `package:portfolio/...` (enforced by
`always_use_package_imports`), so moving a file never breaks its neighbours'
relative paths.

## Routing

[go_router](https://pub.dev/packages/go_router), configured in
`lib/app/router/app_router.dart`:

| Path | Shows |
|---|---|
| `/` | The page, at the top |
| `/about`, `/skills`, `/work`, `/experience`, `/contact` | The page, scrolled to that section once content loads |
| anything else | `NotFoundPage`, with a link home |

Use the constants rather than string literals:
`context.go(AppRoutes.home)`, `AppRoutes.forSection(PortfolioSection.work)`.

Nav clicks still scroll through `NavigationCubit` and don't change the URL, so
tapping "Work" twice scrolls twice, as before. The URL only selects where
the page *starts*.

On the web the default hash strategy is used (`yoursite.com/#/work`), because
it works on every static host with no server config. For clean paths
(`yoursite.com/work`), add `flutter_web_plugins: {sdk: flutter}` to
`pubspec.yaml` and call `usePathUrlStrategy()` (from
`package:flutter_web_plugins/url_strategy.dart`) at the top of `bootstrap()`.
Your host must then rewrite unknown paths to `index.html` (Netlify `_redirects`,
Firebase `rewrites`, or a copied `404.html` on GitHub Pages).

## Localization

Flutter's built-in `gen-l10n`, configured in `l10n.yaml`:

```
lib/core/l10n/
├── arb/app_en.arb     ← every UI string (edit this)
├── gen/               generated AppLocalizations (don't edit)
└── l10n.dart          context.l10n extension + re-export
```

In a widget: `Text(context.l10n.heroViewWork)`. Strings with values use
placeholders: `context.l10n.couldNotOpenUrl(url)`.

The generated code is rebuilt by `flutter pub get`, `flutter run` and
`flutter build`. After editing the ARB, run `make l10n` to refresh the IDE.

**Adding a language:** copy `app_en.arb` to `app_es.arb` (or any locale), change
`@@locale`, translate the values, and run `make l10n`. `supportedLocales`
picks it up on its own. For iOS, also list the locale under
`CFBundleLocalizations` in `ios/Runner/Info.plist`.

Your portfolio *content* (name, project descriptions, job history) is not in
the ARB, because it comes from the API. To translate it, return different
content from the repository per locale.

## Dependency injection

[get_it](https://pub.dev/packages/get_it), set up in
`lib/app/di/injection.dart`. `bootstrap()` calls `configureDependencies(config)`
before `runApp`, which registers:

| Type | Registered as | Backed by |
|---|---|---|
| `AppConfig` | singleton | the entry point's config |
| `Dio` | lazy singleton | `createApiClient(...)`, closed on reset |
| `PortfolioRemoteDataSource` | lazy singleton | the `Dio` above |
| `PortfolioRepository` | lazy singleton | `ApiPortfolioRepository` (or `StaticPortfolioRepository` with `BUNDLED_CONTENT=true`) |

This file is the **composition root**, the one place that decides which
implementation backs each interface.

Widgets don't call `getIt`. `bootstrap()` resolves the dependencies and passes
them to `PortfolioApp`, which exposes them through `RepositoryProvider`. That
keeps widgets on bloc's normal `context.read<T>()` API and lets widget tests
pass fakes through the constructor without touching the locator. Reach for
`getIt<T>()` from plain Dart code that has no `BuildContext` (an API client, an
analytics service). In tests that use the locator, call `resetDependencies()` in
`tearDown`.

## Structure

```
lib/
├── main.dart                    default entry point (ENV via --dart-define)
├── main_development.dart        development entry point
├── main_production.dart         production entry point
├── bootstrap.dart               startup: observer, error hooks, DI, runApp
│
├── app/                         composition — the only layer that sees every feature
│   ├── app.dart                 providers, MaterialApp.router, theme, l10n
│   ├── bloc_observer.dart       bloc logging
│   ├── di/injection.dart        get_it registrations   ← swap implementations here
│   └── router/
│       ├── app_router.dart      routes, AppRoutes paths
│       └── not_found_page.dart
│
├── core/                        shared, feature-agnostic
│   ├── config/app_config.dart   ← what differs per environment (incl. API URL)
│   ├── l10n/                    ARB strings, generated AppLocalizations, context.l10n
│   ├── network/                 Dio client, retry + logging interceptors, ApiException
│   ├── theme/app_theme.dart     colours, type, component themes, tokens
│   ├── utils/                   responsive helpers, url launching, image sources
│   └── widgets/                 SectionShell, Panel, Reveal, Hoverable, grid, DEV badge
│
└── features/
    ├── portfolio/
    │   ├── data/
    │   │   ├── sources/
    │   │   │   ├── portfolio_remote_data_source.dart   GET /api/portfolio
    │   │   │   └── portfolio_config.dart               bundled content
    │   │   ├── models/          API response models (+ strict Json reader)
    │   │   ├── mappers/         icon names → IconData, hex → Color
    │   │   └── repositories/    ApiPortfolioRepository, StaticPortfolioRepository
    │   ├── domain/
    │   │   ├── entities/        Profile, Project, ExperienceItem, ... (+ entities.dart barrel)
    │   │   └── repositories/portfolio_repository.dart   interface
    │   └── presentation/
    │       ├── bloc/            PortfolioBloc, events, states, selectors
    │       ├── pages/home_page.dart   scroll controller, anchors, scroll-spy, deep links
    │       ├── sections/        hero, about, skills, projects, experience, contact
    │       └── widgets/         nav bar + drawer, code card
    ├── navigation/
    │   └── presentation/        NavigationCubit, PortfolioSection + its labels
    └── theme/
        └── presentation/cubit/  ThemeCubit
```

## Tests

```bash
flutter pub get
make check          # dart format + flutter analyze + flutter test
```

`test/` mirrors `lib/`, so the test for `lib/x/y.dart` is `test/x/y_test.dart`:

| File | Covers |
|---|---|
| `test/app/app_test.dart` | load → render, failure messages, refresh failure snackbar, pull-to-refresh, theme toggle, nav scroll |
| `test/app/router/app_router_test.dart` | `/`, section deep links, not-found and back home |
| `test/app/di/injection_test.dart` | what get_it registers for the API and bundled sources |
| `test/core/config/app_config_test.dart` | environment config and the DEV badge |
| `test/core/network/…_test.dart` | error mapping, retry policy, logging, base-URL resolution |
| `test/features/portfolio/data/…_test.dart` | parsing the real API payload; repository → Dio end to end against a fake network |
| `test/features/**/bloc/…_test.dart` | each bloc/cubit (`bloc_test`), incl. refresh and dropped duplicate requests |

`test/helpers/helpers.dart` exports fake repositories, a `FakeHttpAdapter` that
scripts network replies for Dio (`jsonReply`, `errorReply`,
`connectionRefused`, …), and `tester.useDesktopSurface()`.
`test/fixtures/portfolio_response.json` is a real response captured from
portfolio-backend — re-capture it after changing the API.

## Deploy

`make web API_BASE_URL=https://api.yourname.dev` produces a static site in
`build/web/` — drag it into Netlify, or use `firebase deploy`, `gh-pages`,
Cloudflare Pages, S3, anything. For a sub-path (GitHub Pages project sites) add
`BASE_HREF=/your-repo-name/`.

The site calls the API from the visitor's browser, so the API must allow the
site's origin: portfolio-backend allows any origin to read by default
(`CORS_ORIGINS=*`), or list your site's domain there.

Store builds are `make appbundle` and `make ipa`; see
[Building for release](#building-for-release) for the full list and the plain
Flutter commands behind them.

## Left for you

Deliberately not included, since they depend on choices you'll want to make:
a contact form backend, analytics, a blog, and real project screenshots. The
routing, l10n and DI are already in place, so a blog is a new feature folder and
a couple of routes (see [Architecture](#architecture)). Persisting the theme choice between visits is a small one —
swap `ThemeCubit` for a `HydratedCubit` and the API stays identical.
