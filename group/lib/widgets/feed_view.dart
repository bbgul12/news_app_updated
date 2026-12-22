import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../data/models/article.dart';
import '../routes.dart';
import '../state/feed_controller.dart';
import 'article_cards.dart';
import 'layout.dart';
import 'state_views.dart';

class FeedView extends StatelessWidget {
  const FeedView({
    super.key,
    required this.controller,
    this.headerSlivers = const [],
    this.heroFirst = false,
    this.emptyBuilder,
    this.bottomPadding = 24,
    this.itemBuilder,
    this.scrollController,
    this.leadingCount = 0,
    this.leadingBuilder,
    this.listTitle,
  });

  final int leadingCount;
  final Widget Function(BuildContext, List<Article>)? leadingBuilder;

  final String? listTitle;

  final FeedController controller;
  final List<Widget> headerSlivers;
  final bool heroFirst;
  final WidgetBuilder? emptyBuilder;
  final double bottomPadding;
  final Widget Function(BuildContext, Article, int)? itemBuilder;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.axis == Axis.vertical &&
                n.metrics.extentAfter < 500) {
              c.loadMore();
            }
            return false;
          },
          child: RefreshIndicator(
            color: AppColors.ink,
            backgroundColor: AppColors.surface,
            onRefresh: c.refresh,
            child: CustomScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              slivers: [
                ...headerSlivers,
                ..._body(context, c),
                SliverToBoxAdapter(child: SizedBox(height: bottomPadding)),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, FeedController c) {
    const pad = EdgeInsets.symmetric(horizontal: 16);

    if (c.loading && c.items.isEmpty) {
      return [
        SliverPadding(
          padding: pad,
          sliver: SliverList.list(children: [
            if (heroFirst) ...[
              const Shimmer(child: SkeletonBox(height: 220, radius: Radii.hero)),
              const SizedBox(height: 12),
            ],
            for (var i = 0; i < 5; i++) ...[
              const Shimmer(child: TileSkeleton()),
              const SizedBox(height: 10),
            ],
          ]),
        ),
      ];
    }

    if (c.error != null && c.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: SizedBox(
            height: 460,
            child: ErrorStateView(
              error: c.error!,
              onRetry: c.refresh,
              onShowCached: c.loadCached,
              onViewSaved: () => AppRoutes.goToTab(context, 2),
            ),
          ),
        ),
      ];
    }

    if (c.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: emptyBuilder?.call(context) ??
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('No stories here right now.',
                      style: AppText.secondary),
                ),
              ),
        ),
      ];
    }

    var items = c.items;
    List<Article> leading = const [];
    if (leadingBuilder != null && leadingCount > 0) {
      final n = leadingCount.clamp(0, items.length);
      leading = items.sublist(0, n);
      items = items.sublist(n);
    }
    final hero = heroFirst && items.isNotEmpty ? items.first : null;
    final rest = hero == null ? items : items.sublist(1);

    return [
      if (c.fromCache)
        SliverPadding(
          padding: pad,
          sliver: SliverToBoxAdapter(child: CachedBanner(onRefresh: c.refresh)),
        ),
      if (leading.isNotEmpty)
        SliverToBoxAdapter(child: leadingBuilder!(context, leading)),
      if (listTitle != null && rest.isNotEmpty)
        SliverPadding(
          padding: pad,
          sliver: SliverToBoxAdapter(child: SectionHeader(listTitle!)),
        ),
      if (hero != null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverToBoxAdapter(
            child: FadeInItem(
              index: 0,
              child: HeroArticleCard(hero,
                  height: Breakpoints.isWide(context) ? 320 : 230),
            ),
          ),
        ),
      SliverPadding(
        padding: pad,
        sliver: SliverLayoutBuilder(
          builder: (context, constraints) {
            final cols = Breakpoints.columns(constraints.crossAxisExtent);
            Widget build(BuildContext ctx, int i) => FadeInItem(
                  index: i,
                  child: itemBuilder?.call(ctx, rest[i], i) ??
                      ArticleListTile(rest[i]),
                );
            if (cols == 1) {
              return SliverList.separated(
                itemCount: rest.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: build,
              );
            }
            return SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 96,
              ),
              itemCount: rest.length,
              itemBuilder: build,
            );
          },
        ),
      ),
      SliverToBoxAdapter(child: _footer(c)),
    ];
  }

  Widget _footer(FeedController c) {
    if (c.loadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.6)),
            const SizedBox(width: 8),
            Text('Loading more stories', style: AppText.caption),
          ],
        ),
      );
    }
    if (c.loadMoreError != null) {
      return InlineError(
          message: c.loadMoreError!.title, onRetry: c.loadMore);
    }
    return const SizedBox(height: 8);
  }
}
