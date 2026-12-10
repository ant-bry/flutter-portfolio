import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';

void main() {
  group('NavigationCubit', () {
    test('starts on the home section, unscrolled', () {
      final cubit = NavigationCubit();
      expect(cubit.state.activeSection, PortfolioSection.home);
      expect(cubit.state.isScrolled, isFalse);
      expect(cubit.state.scrollRequest, isNull);
      cubit.close();
    });

    blocTest<NavigationCubit, NavigationState>(
      'selecting a section marks it active and requests a scroll',
      build: NavigationCubit.new,
      act: (cubit) => cubit.sectionSelected(PortfolioSection.work),
      expect: () => [
        const NavigationState(
          activeSection: PortfolioSection.work,
          scrollRequest: ScrollRequest(section: PortfolioSection.work, id: 0),
        ),
      ],
    );

    blocTest<NavigationCubit, NavigationState>(
      'selecting the same section twice emits a distinct request',
      build: NavigationCubit.new,
      act: (cubit) => cubit
        ..sectionSelected(PortfolioSection.work)
        ..sectionSelected(PortfolioSection.work),
      expect: () => [
        const NavigationState(
          activeSection: PortfolioSection.work,
          scrollRequest: ScrollRequest(section: PortfolioSection.work, id: 0),
        ),
        const NavigationState(
          activeSection: PortfolioSection.work,
          scrollRequest: ScrollRequest(section: PortfolioSection.work, id: 1),
        ),
      ],
    );

    blocTest<NavigationCubit, NavigationState>(
      'handling a request clears it',
      build: NavigationCubit.new,
      act: (cubit) => cubit
        ..sectionSelected(PortfolioSection.about)
        ..scrollRequestHandled(),
      skip: 1,
      expect: () => [
        const NavigationState(activeSection: PortfolioSection.about),
      ],
    );

    blocTest<NavigationCubit, NavigationState>(
      'reportPosition emits once and then ignores identical measurements',
      build: NavigationCubit.new,
      act: (cubit) => cubit
        ..reportPosition(
          activeSection: PortfolioSection.skills,
          isScrolled: true,
        )
        ..reportPosition(
          activeSection: PortfolioSection.skills,
          isScrolled: true,
        ),
      expect: () => [
        const NavigationState(
          activeSection: PortfolioSection.skills,
          isScrolled: true,
        ),
      ],
    );
  });
}
