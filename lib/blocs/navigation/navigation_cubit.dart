import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'navigation_state.dart';

/// Tracks which section the visitor is looking at and requests scrolls.
///
/// A cubit rather than a bloc: these are direct UI intents with no need for
/// event transformation or an audit trail.
///
/// Measuring *where* a section sits is render-layer work, so the page reports
/// its geometry in through [reportPosition]; the cubit just holds the result.
class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(const NavigationState());

  int _requestId = 0;

  /// Called by the nav bar, the drawer, the hero buttons and "back to top".
  void sectionSelected(PortfolioSection section) {
    emit(
      state.copyWith(
        activeSection: section,
        scrollRequest: ScrollRequest(section: section, id: _requestId++),
      ),
    );
  }

  /// Called by the page once it has animated to the requested section.
  void scrollRequestHandled() {
    emit(state.copyWith(clearScrollRequest: true));
  }

  /// Called on every scroll frame with what the view measured.
  void reportPosition({
    required PortfolioSection activeSection,
    required bool isScrolled,
  }) {
    if (activeSection == state.activeSection &&
        isScrolled == state.isScrolled) {
      return;
    }
    emit(state.copyWith(activeSection: activeSection, isScrolled: isScrolled));
  }
}
