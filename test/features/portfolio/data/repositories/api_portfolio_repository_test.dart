import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/api_client.dart';
import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/features/portfolio/data/repositories/api_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/data/sources/portfolio_remote_data_source.dart';

import '../../../../helpers/helpers.dart';

/// The full stack below the bloc — repository → data source → Dio with its
/// interceptors — with only the network faked.
void main() {
  group('ApiPortfolioRepository', () {
    late FakeHttpAdapter adapter;

    ApiPortfolioRepository repository(List<FakeReply> replies) {
      adapter = FakeHttpAdapter(replies);
      final dio = createApiClient(
        baseUrl: 'https://api.test',
        retryDelays: const [Duration.zero, Duration.zero],
        httpClientAdapter: adapter,
      );
      return ApiPortfolioRepository(remote: PortfolioRemoteDataSource(dio));
    }

    test('fetches GET /api/portfolio and maps it to content', () async {
      final content = await repository([jsonReply(portfolioFixture())])
          .fetchContent();

      expect(content.profile.role, 'Flutter Developer');
      expect(content.projects, hasLength(6));
      expect(adapter.requests.single.method, 'GET');
      expect(
        adapter.requests.single.uri.toString(),
        'https://api.test/api/portfolio',
      );
    });

    test('rides out a blip: retries, then succeeds', () async {
      final content = await repository([
        connectionRefused(),
        errorReply(503),
        jsonReply(portfolioFixture()),
      ]).fetchContent();

      expect(content.socials, hasLength(4));
      expect(adapter.requests, hasLength(3));
    });

    test('reports an unreachable API as NoConnectionException', () async {
      await expectLater(
        repository([
          connectionRefused(),
          connectionRefused(),
          connectionRefused(),
        ]).fetchContent(),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('reports a timeout as RequestTimeoutException', () async {
      await expectLater(
        repository([receiveTimeout(), receiveTimeout(), receiveTimeout()])
            .fetchContent(),
        throwsA(isA<RequestTimeoutException>()),
      );
    });

    test('reports a 500 as ServerErrorException without retrying', () async {
      await expectLater(
        repository([errorReply(500, code: 'INTERNAL_ERROR')]).fetchContent(),
        throwsA(
          isA<ServerErrorException>().having(
            (e) => e.statusCode,
            'status',
            500,
          ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('reports a 404 as ClientErrorException', () async {
      await expectLater(
        repository([errorReply(404, code: 'NOT_FOUND')]).fetchContent(),
        throwsA(
          isA<ClientErrorException>().having(
            (e) => e.code,
            'code',
            'NOT_FOUND',
          ),
        ),
      );
    });

    test('rejects a non-JSON body (wrong API_BASE_URL)', () async {
      await expectLater(
        repository([textReply('<!doctype html><title>Not the API</title>')])
            .fetchContent(),
        throwsA(isA<InvalidResponseException>()),
      );
    });

    test('rejects a payload with the wrong shape', () async {
      final broken = portfolioFixture()..['projects'] = 'nope';
      await expectLater(
        repository([jsonReply(broken)]).fetchContent(),
        throwsA(
          isA<InvalidResponseException>().having(
            (e) => e.message,
            'message',
            contains('"projects"'),
          ),
        ),
      );
    });

    test('rejects content with no profile yet', () async {
      final noProfile = portfolioFixture()..['profile'] = null;
      await expectLater(
        repository([jsonReply(noProfile)]).fetchContent(),
        throwsA(
          isA<InvalidResponseException>().having(
            (e) => e.message,
            'message',
            contains('no profile'),
          ),
        ),
      );
    });
  });
}
