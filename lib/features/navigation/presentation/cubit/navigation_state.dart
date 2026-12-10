part of 'navigation_cubit.dart';

/// The page's sections, in the order they appear. This drives the nav bar, the
/// drawer, the scroll anchors and the `/<section>` deep links.
///
/// Adding a section means touching this enum, its label in
/// `portfolio_section_label.dart` (plus the ARB string), and `HomePage`.
enum PortfolioSection {
  home,
  about,
  skills,
  work,
  experience,
  contact;

  /// Resolves a URL path segment (`work`, `about`, ...) to a section, or null.
  static PortfolioSection? fromPath(String? segment) =>
      segment == null ? null : values.asNameMap()[segment];
}

/// A one-shot request from the nav to the scroll view.
///
/// [id] makes two requests for the same section distinct, so tapping "Work"
/// twice scrolls twice.
final class ScrollRequest extends Equatable {
  const ScrollRequest({required this.section, required this.id});

  final PortfolioSection section;
  final int id;

  @override
  List<Object?> get props => [section, id];
}

final class NavigationState extends Equatable {
  const NavigationState({
    this.activeSection = PortfolioSection.home,
    this.isScrolled = false,
    this.scrollRequest,
  });

  /// Section currently under the nav bar — drives the active underline.
  final PortfolioSection activeSection;

  /// True once the page has moved, which fades in the nav bar's background.
  final bool isScrolled;

  /// Non-null while a scroll-to-section is pending.
  final ScrollRequest? scrollRequest;

  NavigationState copyWith({
    PortfolioSection? activeSection,
    bool? isScrolled,
    ScrollRequest? scrollRequest,
    bool clearScrollRequest = false,
  }) {
    return NavigationState(
      activeSection: activeSection ?? this.activeSection,
      isScrolled: isScrolled ?? this.isScrolled,
      scrollRequest: clearScrollRequest
          ? null
          : scrollRequest ?? this.scrollRequest,
    );
  }

  @override
  List<Object?> get props => [activeSection, isScrolled, scrollRequest];
}
