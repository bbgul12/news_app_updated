import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/api_config.dart';
import '../models/article.dart';
import '../models/news_source.dart';
import 'news_exception.dart';

class ArticlePage {
  const ArticlePage(this.articles, this.totalResults, {this.fromCache = false});
  final List<Article> articles;
  final int totalResults;
  final bool fromCache;

  bool hasMore(int page) => page * ApiConfig.pageSize < totalResults;
}

class NewsApiService {
  NewsApiService({http.Client? client, SharedPreferences? prefs})
      : _client = client ?? http.Client(),
        _prefsOrNull = prefs;

  final http.Client _client;
  SharedPreferences? _prefsOrNull;

  static const _cachePrefix = 'cache:';

  Future<SharedPreferences> get _store async =>
      _prefsOrNull ??= await SharedPreferences.getInstance();

  Future<ArticlePage> topHeadlines({
    String? country = 'us',
    String? category,
    String? sources,
    String? query,
    int page = 1,
    int pageSize = ApiConfig.pageSize,
    bool cacheOnly = false,
  }) async {
    final params = <String, String>{
      if (sources == null && country != null) 'country': country,
      if (sources == null && category != null) 'category': category,
      'sources': ?sources,
      if (query != null && query.isNotEmpty) 'q': query,
      'page': '$page',
      'pageSize': '$pageSize',
    };
    final json = await _get('/top-headlines', params, cacheOnly: cacheOnly);
    return _parseArticles(json, category: category);
  }

  Future<ArticlePage> everything({
    required String query,
    String? sources,
    String sortBy = 'publishedAt',
    DateTime? from,
    String language = 'en',
    int page = 1,
    String? category,
    bool cacheOnly = false,
  }) async {
    if (query.trim().isEmpty && (sources == null || sources.isEmpty)) {
      throw const NewsException(
          NewsErrorKind.badRequest, 'Type something to search for.');
    }
    final params = <String, String>{
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (sources != null && sources.isNotEmpty) 'sources': sources,
      'sortBy': sortBy,
      'language': language,
      if (from != null) 'from': from.toUtc().toIso8601String().split('.').first,
      'page': '$page',
      'pageSize': '${ApiConfig.pageSize}',
    };
    final json = await _get('/everything', params, cacheOnly: cacheOnly);
    return _parseArticles(json, category: category);
  }

  Future<List<NewsSource>> sources({
    String? category,
    String language = 'en',
    String? country,
    bool cacheOnly = false,
  }) async {
    final json = await _get(
      '/top-headlines/sources',
      {
        'category': ?category,
        'language': language,
        'country': ?country,
      },
      cacheOnly: cacheOnly,
    );
    final list = (json['sources'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(NewsSource.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
    return list;
  }

  ArticlePage _parseArticles(Map<String, dynamic> json, {String? category}) {
    final articles = (json['articles'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map((a) => Article.fromJson(a, category: category))
        .where((a) => !a.isRemoved && a.url.isNotEmpty)
        .toList();
    return ArticlePage(
      articles,
      (json['totalResults'] as num?)?.toInt() ?? articles.length,
      fromCache: json['__cached'] == true,
    );
  }

  String _cacheKey(String path, Map<String, String> params) {
    final sorted = params.keys.toList()..sort();
    return '$_cachePrefix$path?${sorted.map((k) => '$k=${params[k]}').join('&')}';
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> params, {
    bool cacheOnly = false,
  }) async {
    final store = await _store;
    final key = _cacheKey(path, params);

    if (cacheOnly) {
      final cached = store.getString(key);
      if (cached == null) {
        throw const NewsException(
            NewsErrorKind.server, 'No saved stories are available yet.');
      }
      return (jsonDecode(cached) as Map<String, dynamic>)..['__cached'] = true;
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: {...params, 'apiKey': ApiConfig.apiKey});

    http.Response response;
    try {
      response = await _client.get(uri).timeout(ApiConfig.requestTimeout);
    } on TimeoutException {
      throw NewsException(NewsErrorKind.timeout, 'Request timed out',
          hasCache: store.containsKey(key));
    } on http.ClientException catch (e) {
      throw NewsException(NewsErrorKind.noConnection, e.message,
          hasCache: store.containsKey(key));
    } catch (e) {
      throw NewsException(NewsErrorKind.noConnection, e.toString(),
          hasCache: store.containsKey(key));
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw NewsException(NewsErrorKind.server, 'Malformed response',
          statusCode: response.statusCode, hasCache: store.containsKey(key));
    }

    if (response.statusCode == 200 && body['status'] == 'ok') {
      unawaited(store.setString(key, jsonEncode(body)).catchError((_) => false));
      return body;
    }

    final message = body['message'] as String? ?? 'Unknown error';
    final kind = switch (response.statusCode) {
      401 => NewsErrorKind.unauthorized,
      429 => NewsErrorKind.rateLimited,
      400 => NewsErrorKind.badRequest,
      _ => NewsErrorKind.server,
    };
    throw NewsException(kind, message,
        statusCode: response.statusCode, hasCache: store.containsKey(key));
  }
}
