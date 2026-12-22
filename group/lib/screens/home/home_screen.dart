import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/article.dart';
import '../../data/models/news_category.dart';
import '../../data/services/news_api_service.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../state/feed_controller.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/chips.dart';
import '../../widgets/feed_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/logo.dart';
import '../shell/main_shell.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NewsCategory? _category;
  late final FeedController _feed;
  late String _country;

  @override
  void initState() {
    super.initState();
    _country = context.read<AppState>().country.code;
    _feed = FeedController(_fetcher());
  }

  static const _topMix = [
    NewsCategory.general,
    NewsCategory.business,
    NewsCategory.technology,
  ];

  PageFetcher _fetcher() {
    final api = context.read<NewsApiService>();
    final category = _category;
    final country = _country;
    if (category == null) {
      return (page, cacheOnly) async {
        Object? firstError;
        StackTrace? firstTrace;
        Future<ArticlePage?> one(NewsCategory c) async {
          try {
            final p = await api.topHeadlines(
              country: country,
              category: c.name,
              page: page,
              pageSize: 7,
              cacheOnly: cacheOnly,
            );
            return ArticlePage(
              [for (final a in p.articles) a.withCategory(c.name)],
              p.totalResults,
              fromCache: p.fromCache,
            );
          } catch (e, s) {
            firstError ??= e;
            firstTrace ??= s;
            return null;
          }
        }

        final pages = await Future.wait([for (final c in _topMix) one(c)]);
        final ok = pages.whereType<ArticlePage>().toList();
        if (ok.isEmpty) Error.throwWithStackTrace(firstError!, firstTrace!);
        final longest = ok
            .map((p) => p.articles.length)
            .reduce((a, b) => a > b ? a : b);
        return ArticlePage(
          [
            for (var i = 0; i < longest; i++)
              for (final p in ok)
                if (i < p.articles.length) p.articles[i],
          ],
          ok.fold<int>(0, (sum, p) => sum + p.totalResults),
          fromCache: ok.every((p) => p.fromCache),
        );
      };
    }
    return (page, cacheOnly) => api.topHeadlines(
          country: country,
          category: category.name,
          page: page,
          cacheOnly: cacheOnly,
        ).then((p) => ArticlePage(
              [for (final a in p.articles) a.withCategory(category.name)],
              p.totalResults,
              fromCache: p.fromCache,
            ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final country = context.watch<AppState>().country.code;
    if (country != _country) {
      _country = country;
      _feed.updateFetcher(_fetcher());
    }
  }

  void _select(NewsCategory? c) {
    if (c == _category) return;
    setState(() => _category = c);
    _feed.updateFetcher(_fetcher());
  }

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        context.select<AppState, List<NewsCategory>>((s) => s.orderedCategories);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 1100,
          child: FeedView(
            controller: _feed,
            bottomPadding: MainShell.navBarSpace + 16,
            leadingCount: 5,
            listTitle: 'Latest',
            leadingBuilder: (context, items) => _BreakingCarousel(items: items),
            headerSlivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Row(
                    children: [
                      const NewsLogo(size: 24),
                      const Spacer(),
                      CircleIconButton(
                        icon: AppIcons.search,
                        tooltip: 'Search',
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.search),
                      ),
                      const SizedBox(width: 8),
                      CircleIconButton(
                        icon: AppIcons.bell,
                        tooltip: 'Notifications',
                        badge: true,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.notifications),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      PillChip(
                        label: 'Top',
                        dense: true,
                        selected: _category == null,
                        onTap: () => _select(null),
                      ),
                      for (final c in categories) ...[
                        const SizedBox(width: 8),
                        PillChip(
                          label: c.label,
                          dense: true,
                          selected: _category == c,
                          onTap: () => _select(c),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    'Breaking News',
                    actionLabel: 'See all',
                    onAction: () =>
                        Navigator.of(context).pushNamed(AppRoutes.topHeadlines),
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

class _BreakingCarousel extends StatefulWidget {
  const _BreakingCarousel({required this.items});
  final List<Article> items;

  @override
  State<_BreakingCarousel> createState() => _BreakingCarouselState();
}

class _BreakingCarouselState extends State<_BreakingCarousel> {
  PageController? _pc;
  double _fraction = 0;
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      final pc = _pc;
      if (pc == null || !pc.hasClients || widget.items.length < 2) return;
      final next = (_index + 1) % widget.items.length;
      pc.animateToPage(next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final fraction = c.maxWidth >= 1000
          ? 0.42
          : c.maxWidth >= 700
              ? 0.6
              : 0.86;
      if (_pc == null || _fraction != fraction) {
        _pc?.dispose();
        _fraction = fraction;
        _pc = PageController(viewportFraction: fraction, initialPage: _index);
      }
      final height = c.maxWidth >= 700 ? 240.0 : 200.0;
      return Column(
        children: [
          SizedBox(
            height: height,
            child: PageView.builder(
              controller: _pc,
              padEnds: false,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => Padding(
                padding: EdgeInsets.only(left: i == 0 ? 16 : 6, right: 6),
                child: AnimatedScale(
                  scale: i == _index ? 1 : 0.96,
                  duration: const Duration(milliseconds: 300),
                  child: HeroArticleCard(
                    widget.items[i],
                    height: height,
                    live: true,
                    tag: 'Breaking',
                    heroSuffix: 'breaking',
                    showBookmark: false,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.items.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index ? AppColors.ink : AppColors.muted,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      );
    });
  }
}
