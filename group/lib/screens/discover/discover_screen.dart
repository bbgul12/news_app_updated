import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/news_category.dart';
import '../../data/models/news_source.dart';
import '../../data/services/news_api_service.dart';
import '../../data/services/news_exception.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/fields.dart';
import '../../widgets/layout.dart';
import '../../widgets/source_tile.dart';
import '../../widgets/state_views.dart';
import '../shell/main_shell.dart';

const trendingTopics = ['Climate', 'Energy', 'CityLife', 'AI', 'Space', 'Markets'];

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late Future<List<NewsSource>> _sources = _loadSources();

  Future<List<NewsSource>> _loadSources({bool cacheOnly = false}) =>
      context.read<NewsApiService>().sources(cacheOnly: cacheOnly);

  void _retry({bool cacheOnly = false}) =>
      setState(() => _sources = _loadSources(cacheOnly: cacheOnly));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.ink,
          onRefresh: () async {
            _retry();
            await _sources.catchError((_) => <NewsSource>[]);
          },
          child: ResponsiveCenter(
            maxWidth: 900,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, MainShell.navBarSpace + 16),
              children: [
                Text('Discover', style: AppText.display.copyWith(fontSize: 30)),
                Text('News from all around the world',
                    style: AppText.secondary.copyWith(fontSize: 13)),
                const SizedBox(height: 14),
                Hero(
                  tag: 'search-bar',
                  child: Material(
                    type: MaterialType.transparency,
                    child: SearchBarField(
                      readOnly: true,
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.search),
                      trailing: IconButton(
                        tooltip: 'Filters',
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.search),
                        icon: const AppIcon(AppIcons.filter, size: 18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _CategoryGrid(),
                const SizedBox(height: 10),
                const SectionHeader('Trending topics'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in trendingTopics.take(4))
                      PillChip(
                        label: '#$t',
                        dense: true,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.search, arguments: t),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                SectionHeader(
                  'Sources',
                  actionLabel: 'See all',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.sources),
                ),
                FutureBuilder<List<NewsSource>>(
                  future: _sources,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return Column(
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            const Shimmer(child: SkeletonBox(height: 58, radius: 16)),
                            const SizedBox(height: 8),
                          ],
                        ],
                      );
                    }
                    if (snap.hasError) {
                      final e = snap.error is NewsException
                          ? snap.error as NewsException
                          : NewsException(NewsErrorKind.server, '${snap.error}');
                      return Column(
                        children: [
                          InlineError(message: e.title, onRetry: _retry),
                          if (e.hasCache)
                            TextLink('Show last loaded sources',
                                onTap: () => _retry(cacheOnly: true)),
                        ],
                      );
                    }
                    final followed = context.watch<AppState>().followedSources;
                    final list = [...snap.data!]..sort((a, b) {
                        final fa = followed.contains(a.id) ? 0 : 1;
                        final fb = followed.contains(b.id) ? 0 : 1;
                        return fa - fb;
                      });
                    return Column(
                      children: [
                        for (final (i, s) in list.take(3).indexed) ...[
                          FadeInItem(index: i, child: SourceTile(s, showCategory: false)),
                          const SizedBox(height: 8),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cats = NewsCategory.values
        .where((c) => c != NewsCategory.general)
        .toList();
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 600 ? 3 : 2;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cats.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.1,
        ),
        itemBuilder: (context, i) {
          final cat = cats[i];
          return FadeInItem(
            index: i,
            child: PressableCard(
              radius: 12,
              onTap: () => Navigator.of(context)
                  .pushNamed(AppRoutes.category, arguments: cat),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'cat-${cat.name}',
                    child: Image.asset(cat.cover, fit: BoxFit.cover, cacheWidth: 500),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x000E1116), Color(0x800E1116)],
                      ),
                    ),
                  ),
                  Positioned(left: 8, bottom: 8, child: PhotoTag(cat.label)),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
