import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/services/news_api_service.dart';
import '../../state/app_state.dart';
import '../../state/feed_controller.dart';
import '../../widgets/feed_view.dart';
import '../../widgets/layout.dart';

class TopHeadlinesScreen extends StatefulWidget {
  const TopHeadlinesScreen({super.key});

  @override
  State<TopHeadlinesScreen> createState() => _TopHeadlinesScreenState();
}

class _TopHeadlinesScreenState extends State<TopHeadlinesScreen> {
  late final FeedController _feed;

  @override
  void initState() {
    super.initState();
    final api = context.read<NewsApiService>();
    final country = context.read<AppState>().country.code;
    _feed = FeedController((page, cacheOnly) => api
        .topHeadlines(country: country, page: page, cacheOnly: cacheOnly)
        .then((p) => ArticlePage(
            [for (final a in p.articles) a.withCategory('general')],
            p.totalResults,
            fromCache: p.fromCache)));
  }

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 1100,
          child: FeedView(
            controller: _feed,
            heroFirst: true,
            headerSlivers: const [
              SliverToBoxAdapter(child: ScreenHeader(title: 'Top headlines')),
            ],
          ),
        ),
      ),
    );
  }
}
