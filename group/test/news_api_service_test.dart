import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:news_app/data/services/news_api_service.dart';
import 'package:news_app/data/services/news_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _article(String title, {String source = 'Daily Ledger'}) => {
      'source': {'id': 'daily-ledger', 'name': source},
      'author': 'Jordan Blake',
      'title': '$title - $source',
      'description': 'Lead paragraph',
      'url': 'https://example.com/${title.hashCode}',
      'urlToImage': null,
      'publishedAt': '2026-12-09T10:00:00Z',
      'content': 'Body text… [+2400 chars]',
    };

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  NewsApiService service(MockClientHandler handler) =>
      NewsApiService(client: MockClient(handler), prefs: prefs);

  test('parses top headlines, strips source suffix and removed stories',
      () async {
    late Uri requested;
    final api = service((req) async {
      requested = req.url;
      return http.Response(
        jsonEncode({
          'status': 'ok',
          'totalResults': 3,
          'articles': [
            _article('City council approves climate plan'),
            {..._article('[Removed]'), 'title': '[Removed]'},
            _article('Markets steady after rate vote'),
          ],
        }),
        200,
        headers: _jsonHeaders,
      );
    });

    final page = await api.topHeadlines(country: 'us', category: 'business');

    expect(requested.path, '/v2/top-headlines');
    expect(requested.queryParameters['category'], 'business');
    expect(requested.queryParameters['country'], 'us');
    expect(page.articles, hasLength(2));
    expect(page.articles.first.title, 'City council approves climate plan');
    expect(page.articles.first.category, 'business');
    expect(page.articles.first.readMinutes, greaterThanOrEqualTo(2));
    expect(page.fromCache, isFalse);
  });

  test('maps HTTP 429 to rateLimited with a friendly message', () async {
    final api = service((_) async => http.Response(
        jsonEncode({'status': 'error', 'code': 'rateLimited', 'message': 'x'}),
        429));

    expect(
      () => api.topHeadlines(),
      throwsA(isA<NewsException>()
          .having((e) => e.kind, 'kind', NewsErrorKind.rateLimited)
          .having((e) => e.code, 'code', 'Error 429')
          .having((e) => e.isOffline, 'offline', isFalse)),
    );
  });

  test('maps HTTP 401 to unauthorized', () async {
    final api = service((_) async => http.Response(
        jsonEncode({'status': 'error', 'message': 'bad key'}), 401));
    await expectLater(
      api.sources(),
      throwsA(isA<NewsException>()
          .having((e) => e.kind, 'kind', NewsErrorKind.unauthorized)),
    );
  });

  test('network failure becomes noConnection', () async {
    final api = service((_) async => throw http.ClientException('offline'));
    await expectLater(
      api.topHeadlines(),
      throwsA(isA<NewsException>()
          .having((e) => e.kind, 'kind', NewsErrorKind.noConnection)
          .having((e) => e.title, 'title', 'No internet connection')),
    );
  });

  test('malformed JSON is reported as a server error', () async {
    final api = service((_) async => http.Response('<html>oops</html>', 502));
    await expectLater(
      api.topHeadlines(),
      throwsA(isA<NewsException>()
          .having((e) => e.kind, 'kind', NewsErrorKind.server)),
    );
  });

  test('successful responses are cached and served when offline', () async {
    var online = true;
    final api = service((_) async {
      if (!online) throw http.ClientException('offline');
      return http.Response(
          jsonEncode({
            'status': 'ok',
            'totalResults': 1,
            'articles': [_article('Evening trains return this fall')],
          }),
          200,
          headers: _jsonHeaders);
    });

    await api.topHeadlines(country: 'us');
    online = false;

    NewsException? error;
    try {
      await api.topHeadlines(country: 'us');
    } on NewsException catch (e) {
      error = e;
    }
    expect(error?.hasCache, isTrue);

    final cached = await api.topHeadlines(country: 'us', cacheOnly: true);
    expect(cached.fromCache, isTrue);
    expect(cached.articles.single.title, 'Evening trains return this fall');
  });

  test('empty search is rejected before hitting the network', () async {
    var called = false;
    final api = service((_) async {
      called = true;
      return http.Response('{}', 200);
    });
    await expectLater(
      api.everything(query: '   '),
      throwsA(isA<NewsException>()
          .having((e) => e.kind, 'kind', NewsErrorKind.badRequest)),
    );
    expect(called, isFalse);
  });
}
