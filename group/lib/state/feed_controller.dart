import 'package:flutter/foundation.dart';

import '../data/models/article.dart';
import '../data/services/news_api_service.dart';
import '../data/services/news_exception.dart';

typedef PageFetcher = Future<ArticlePage> Function(int page, bool cacheOnly);

class FeedController extends ChangeNotifier {
  FeedController(this._fetch, {bool autoload = true}) {
    if (autoload) load();
  }

  PageFetcher _fetch;

  List<Article> items = [];
  bool loading = false;
  bool loadingMore = false;
  bool fromCache = false;
  bool hasMore = false;

  int total = 0;
  NewsException? error;
  NewsException? loadMoreError;
  int _page = 1;
  int _generation = 0;
  bool _disposed = false;

  bool get isEmpty => !loading && error == null && items.isEmpty;

  void updateFetcher(PageFetcher fetch) {
    _fetch = fetch;
    load();
  }

  Future<void> load({bool cacheOnly = false}) async {
    final gen = ++_generation;
    loading = true;
    error = null;
    loadMoreError = null;
    _notify();
    try {
      final page = await _fetch(1, cacheOnly);
      if (gen != _generation) return;
      items = _dedupe(page.articles);
      total = page.totalResults;
      fromCache = page.fromCache;
      _page = 1;
      hasMore = !page.fromCache && page.hasMore(1) && items.isNotEmpty;
    } on NewsException catch (e) {
      if (gen != _generation) return;
      error = e;
    } catch (e) {
      if (gen != _generation) return;
      error = NewsException(NewsErrorKind.server, e.toString());
    } finally {
      if (gen == _generation) {
        loading = false;
        _notify();
      }
    }
  }

  Future<void> refresh() => load();

  Future<void> loadCached() => load(cacheOnly: true);

  Future<void> loadMore() async {
    if (loading || loadingMore || !hasMore) return;
    final gen = _generation;
    loadingMore = true;
    loadMoreError = null;
    _notify();
    try {
      final page = await _fetch(_page + 1, false);
      if (gen != _generation) return;
      _page++;
      items = _dedupe([...items, ...page.articles]);
      hasMore = page.hasMore(_page) && page.articles.isNotEmpty;
    } on NewsException catch (e) {
      if (gen != _generation) return;
      if (e.kind == NewsErrorKind.badRequest ||
          e.statusCode == 426) {
        hasMore = false;
      } else {
        loadMoreError = e;
      }
    } finally {
      if (gen == _generation) {
        loadingMore = false;
        _notify();
      }
    }
  }

  List<Article> _dedupe(List<Article> list) {
    final seen = <String>{};
    final seenTitles = <String>{};
    return [
      for (final a in list)
        if (seen.add(a.url) && seenTitles.add(a.title.toLowerCase())) a,
    ];
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
