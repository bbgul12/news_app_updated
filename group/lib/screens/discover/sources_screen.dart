import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../data/models/news_category.dart';
import '../../data/models/news_source.dart';
import '../../data/services/news_api_service.dart';
import '../../data/services/news_exception.dart';
import '../../widgets/chips.dart';
import '../../widgets/layout.dart';
import '../../widgets/source_tile.dart';
import '../../widgets/state_views.dart';

class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key});

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  late Future<List<NewsSource>> _future = _load();
  NewsCategory? _filter;

  Future<List<NewsSource>> _load({bool cacheOnly = false}) =>
      context.read<NewsApiService>().sources(cacheOnly: cacheOnly);

  void _reload({bool cacheOnly = false}) =>
      setState(() => _future = _load(cacheOnly: cacheOnly));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 760,
          child: Column(
            children: [
              const ScreenHeader(title: 'Sources'),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  children: [
                    PillChip(
                      label: 'All',
                      dense: true,
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    for (final c in NewsCategory.values) ...[
                      const SizedBox(width: 8),
                      PillChip(
                        label: c.label,
                        dense: true,
                        selected: _filter == c,
                        onTap: () => setState(() => _filter = c),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<NewsSource>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return Shimmer(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: 8,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, _) =>
                              const SkeletonBox(height: 62, radius: 16),
                        ),
                      );
                    }
                    if (snap.hasError) {
                      final e = snap.error is NewsException
                          ? snap.error as NewsException
                          : NewsException(NewsErrorKind.server, '${snap.error}');
                      return ErrorStateView(
                        error: e,
                        onRetry: _reload,
                        onShowCached: () => _reload(cacheOnly: true),
                      );
                    }
                    final list = snap.data!
                        .where((s) => _filter == null || s.category == _filter!.name)
                        .toList();
                    if (list.isEmpty) {
                      return const EmptyStateView(
                        icon: AppIcons.document,
                        title: 'No sources in this category',
                        message: 'Try another category.',
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async {
                        _reload();
                        await _future.catchError((_) => <NewsSource>[]);
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) =>
                            FadeInItem(index: i, child: SourceTile(list[i])),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
