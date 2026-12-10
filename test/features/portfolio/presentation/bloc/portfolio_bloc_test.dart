import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_bloc.dart';

import '../../../../helpers/fake_repositories.dart';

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
      // Reported through addError so the BlocObserver logs it.
      errors: () => [isA<Exception>()],
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'keeps the content on screen when a refresh fails',
      build: () => PortfolioBloc(
        repository: const FailingPortfolioRepository(
          NoConnectionException('offline'),
        ),
      ),
      seed: () =>
          PortfolioState(status: PortfolioStatus.success, content: content),
      act: (bloc) => bloc.add(const PortfolioRequested()),
      expect: () => [
        isA<PortfolioState>()
            .having((s) => s.status, 'status', PortfolioStatus.loading)
            .having((s) => s.isRefreshing, 'isRefreshing', isTrue)
            .having((s) => s.content, 'content', content),
        PortfolioState(
          status: PortfolioStatus.failure,
          content: content,
          error: const NoConnectionException('offline'),
        ),
      ],
      errors: () => [isA<NoConnectionException>()],
    );

    blocTest<PortfolioBloc, PortfolioState>(
      'replaces the content when a refresh succeeds',
      build: () => PortfolioBloc(repository: FakePortfolioRepository(content)),
      seed: () => PortfolioState(
        status: PortfolioStatus.failure,
        content: content,
        error: const ServerErrorException(503, 'down'),
      ),
      act: (bloc) => bloc.add(const PortfolioRequested()),
      expect: () => [
        PortfolioState(status: PortfolioStatus.loading, content: content),
        PortfolioState(status: PortfolioStatus.success, content: content),
      ],
    );

    test('drops requests while one is already in flight', () async {
      final pending = Completer<PortfolioContent>();
      final repository = ScriptedPortfolioRepository([() => pending.future]);
      final bloc = PortfolioBloc(repository: repository);
      addTearDown(bloc.close);

      bloc
        ..add(const PortfolioRequested())
        ..add(const PortfolioRequested())
        ..add(const PortfolioRequested());
      await pumpEventQueue();
      pending.complete(content);
      await pumpEventQueue();

      expect(repository.calls, 1);
      expect(bloc.state.status, PortfolioStatus.success);
    });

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
}
