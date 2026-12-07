import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/blocs/portfolio/portfolio_bloc.dart';
import 'package:portfolio/data/portfolio_repository.dart';
import 'package:portfolio/models/models.dart';

import '../helpers/fake_repositories.dart';

void main() {
  group('PortfolioBloc', () {
    late PortfolioContent content;

    setUpAll(() async {
      content = await const StaticPortfolioRepository().fetchContent();
    });

    test('starts in the initial state', () {
      final bloc = PortfolioBloc(repository: FakePortfolioRepository(content));
      expect(bloc.state, const PortfolioState());
      expect(bloc.state.isLoading, isTrue);
      bloc.close();
    });

    blocTest<PortfolioBloc, PortfolioState>(
      'emits [loading, success] with the repository content',
      build: () => PortfolioBloc(repository: FakePortfolioRepository(content)),
      act: (bloc) => bloc.add(const PortfolioRequested()),
      expect: () => [
        const PortfolioState(status: PortfolioStatus.loading),
        PortfolioState(status: PortfolioStatus.success, content: content),
      ],
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'emits [loading, failure] when the repository throws',
      build: () =>
          PortfolioBloc(repository: const FailingPortfolioRepository()),
      act: (bloc) => bloc.add(const PortfolioRequested()),
      expect: () => [
        const PortfolioState(status: PortfolioStatus.loading),
        isA<PortfolioState>()
            .having((s) => s.status, 'status', PortfolioStatus.failure)
            .having((s) => s.error, 'error', isNotNull)
            .having((s) => s.content, 'content', isNull),
      ],
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'recovers on retry after a failure',
      build: () => PortfolioBloc(repository: FakePortfolioRepository(content)),
      seed: () =>
          const PortfolioState(status: PortfolioStatus.failure, error: 'boom'),
      act: (bloc) => bloc.add(const PortfolioRequested()),
      expect: () => [
        const PortfolioState(status: PortfolioStatus.loading),
        PortfolioState(status: PortfolioStatus.success, content: content),
      ],
    );
  });

  group('StaticPortfolioRepository', () {
    test('maps the config into content', () async {
      final content = await const StaticPortfolioRepository().fetchContent();

      expect(content.profile.name, isNotEmpty);
      expect(content.projects, isNotEmpty);
      expect(content.skillGroups, isNotEmpty);
      expect(
        content.featuredProjects.every((project) => project.featured),
        isTrue,
      );
      expect(
        content.otherProjects.every((project) => !project.featured),
        isTrue,
      );
      expect(
        content.featuredProjects.length + content.otherProjects.length,
        content.projects.length,
      );
    });
  });
}
