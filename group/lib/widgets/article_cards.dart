import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../core/utils/formatters.dart';
import '../data/models/article.dart';
import '../routes.dart';
import '../state/app_state.dart';
import 'app_icon.dart';
import 'article_image.dart';
import 'chips.dart';
import 'glass.dart';

String articleMeta(Article a, {bool withRead = true}) {
  final parts = [
    a.sourceName,
    if (a.publishedAt != null) timeAgo(a.publishedAt),
    if (withRead) '${a.readMinutes} min read',
  ];
  return parts.join(' · ');
}

class BookmarkButton extends StatelessWidget {
  const BookmarkButton(this.article,
      {super.key, this.onPhoto = false, this.size = 20});

  final Article article;
  final bool onPhoto;
  final double size;

  @override
  Widget build(BuildContext context) {
    final saved =
        context.select<AppState, bool>((s) => s.isBookmarked(article));
    final color = saved
        ? AppColors.accent
        : (onPhoto ? Colors.white : AppColors.ink);
    return IconButton(
      tooltip: saved ? 'Remove bookmark' : 'Save story',
      visualDensity: VisualDensity.compact,
      onPressed: () {
        final added = context.read<AppState>().toggleBookmark(article);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(added ? 'Saved to bookmarks' : 'Removed from bookmarks'),
          ));
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: AppIcon(
          saved ? AppIcons.bookmarkFilled : AppIcons.bookmark,
          key: ValueKey(saved),
          size: size,
          color: color,
        ),
      ),
    );
  }
}

class ArticleListTile extends StatelessWidget {
  const ArticleListTile(
    this.article, {
    super.key,
    this.showBookmark = true,
    this.trailing,
    this.onTap,
    this.showImage = true,
  });

  final Article article;
  final bool showBookmark;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onTap: onTap ?? () => AppRoutes.openArticle(context, article),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            if (showImage)
              Hero(
                tag: 'img-${article.url}-tile',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 84,
                    height: 76,
                    child: ArticleImage(article, cacheWidth: 260),
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryLabel(article.categoryLabel),
                  const SizedBox(height: 3),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headlineSmall.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    articleMeta(article),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            trailing ??
                (showBookmark ? BookmarkButton(article) : const SizedBox()),
          ],
        ),
      ),
    );
  }
}

class HeroArticleCard extends StatelessWidget {
  const HeroArticleCard(
    this.article, {
    super.key,
    this.height = 220,
    this.tag,
    this.live = false,
    this.showBookmark = true,
    this.heroSuffix = 'hero',
  });

  final Article article;
  final double height;
  final String? tag;
  final bool live;
  final bool showBookmark;
  final String heroSuffix;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      radius: Radii.hero,
      onTap: () => AppRoutes.openArticle(context, article,
          heroTag: 'img-${article.url}-$heroSuffix'),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'img-${article.url}-$heroSuffix',
              child: ArticleImage(article, cacheWidth: 900),
            ),
            const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.photoScrim)),
            Positioned(
              left: 14,
              top: 12,
              child: live
                  ? LiveTag(tag ?? 'Breaking')
                  : PhotoTag(tag ?? article.categoryLabel),
            ),
            if (showBookmark)
              Positioned(
                right: 6,
                top: 4,
                child: BookmarkButton(article, onPhoto: true),
              ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Glass(
                style: GlassStyle.clear,
                borderRadius: BorderRadius.circular(12),
                padding: const EdgeInsets.all(8),
                shadow: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.headline.copyWith(
                          color: Colors.white, fontSize: 19, height: 1.22),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      articleMeta(article),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption
                          .copyWith(color: Colors.white.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CompactArticleRow extends StatelessWidget {
  const CompactArticleRow(this.article, {super.key, this.subtitle});

  final Article article;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onTap: () => AppRoutes.openArticle(context, article),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryLabel(article.categoryLabel),
                  const SizedBox(height: 3),
                  Text(article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.headlineSmall.copyWith(fontSize: 15)),
                  const SizedBox(height: 3),
                  Text(subtitle ?? articleMeta(article),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(fontSize: 11)),
                ],
              ),
            ),
            BookmarkButton(article),
          ],
        ),
      ),
    );
  }
}

class PressableCard extends StatefulWidget {
  const PressableCard({
    super.key,
    required this.child,
    this.onTap,
    this.radius = Radii.card,
    this.color = AppColors.surface,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final Color color;

  @override
  State<PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<PressableCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    return AnimatedScale(
      scale: _down ? 0.98 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: const [
            BoxShadow(
                color: Color(0x0A0E1116), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Material(
          color: widget.color,
          borderRadius: r,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _down = v),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
