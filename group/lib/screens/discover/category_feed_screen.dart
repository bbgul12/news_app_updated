import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/news_category.dart';
import '../../data/services/news_api_service.dart';
import '../../state/app_state.dart';
import '../../state/feed_controller.dart';
import '../../widgets/feed_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/segmented.dart';

class CategoryFeedScreen extends StatefulWidget {
  const CategoryFeedScreen({super.key, required this.category});
  final NewsCategory category;

  @override
  State<CategoryFeedScreen> createState() => _CategoryFeedScreenState();
}

class _CategoryFeedScreenState extends State<CategoryFeedScreen> {
  int _tab = 0;
  late final FeedController _feed = FeedController(_fetcher());

  PageFetcher _fetcher() {
    final api = context.read<NewsApiService>();
    final country = context.read<AppState>().country.code;
    final cat = widget.category.name;
    if (_tab == 0) {
      return (page, cacheOnly) => api.topHeadlines(
          country: country, category: cat, page: page, cacheOnly: cacheOnly);
    }
    return (page, cacheOnly) => api.everything(
          query: widget.category.label,
          sortBy: 'popularity',
          from: DateTime.now().subtract(const Duration(days: 7)),
          category: cat,
          page: page,
          cacheOnly: cacheOnly,
        );
  }

  void _switch(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    _feed.updateFetcher(_fetcher());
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
            headerSlivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: const BackArrow(),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ScreenHeader(
                    title: widget.category.label, showBack: false, large: true),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Segmented(
                    options: const ['Latest', 'Popular'],
                    index: _tab,
                    onChanged: _switch,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
