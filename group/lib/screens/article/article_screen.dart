import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/article.dart';
import '../../data/models/news_source.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/article_image.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/glass.dart';
import '../../widgets/layout.dart';
import 'article_actions.dart';

class ArticleArgs {
  const ArticleArgs(this.article, {required this.heroTag});
  final Article article;
  final String heroTag;
}

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.args});
  final ArticleArgs args;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  final _scroll = ScrollController();
  double _offset = 0;

  Article get a => widget.args.article;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => setState(() => _offset = _scroll.offset));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _readFull() {
    if (a.url.isEmpty) {
      Navigator.of(context)
          .pushReplacementNamed(AppRoutes.unavailable, arguments: a);
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.webView, arguments: a);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 720;
    final headerH = wide ? 420.0 : 330.0;
    final saved = context.select<AppState, bool>((s) => s.isBookmarked(a));
    final source = NewsSource(id: a.sourceId ?? '', name: a.sourceName);
    final byline = [
      if (a.author != null && a.author!.isNotEmpty && !a.author!.startsWith('http'))
        'By ${a.author}',
      if (a.publishedAt != null) shortDate(a.publishedAt!),
      '${a.readMinutes} min read',
    ].join(' · ');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerH + 40,
            child: Transform.translate(
              offset: Offset(0, -_offset * 0.4),
              child: Hero(
                tag: widget.args.heroTag,
                child: ArticleImage(a),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerH + 40,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x660E1116), Color(0x000E1116), Color(0xD90E1116)],
                    stops: [0, 0.3, 1],
                  ),
                ),
              ),
            ),
          ),
          CustomScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: headerH,
                  child: ResponsiveCenter(
                    maxWidth: 760,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 34),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LiveTag(a.categoryLabel),
                            const SizedBox(height: 10),
                            Text(
                              a.title,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.title.copyWith(
                                  color: Colors.white,
                                  fontSize: wide ? 32 : 24),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ResponsiveCenter(
                  maxWidth: 760,
                  child: Transform.translate(
                    offset: const Offset(0, -18),
                    child: Container(
                      constraints: BoxConstraints(minHeight: size.height * 0.6),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: source.id.isEmpty
                                ? null
                                : () => Navigator.of(context).pushNamed(
                                    AppRoutes.source,
                                    arguments: source),
                            child: Row(
                              children: [
                                Monogram(source.initials, size: 40),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(a.sourceName,
                                          style: AppText.fieldLabel
                                              .copyWith(fontSize: 14)),
                                      Text(byline,
                                          maxLines: 2,
                                          style: AppText.caption
                                              .copyWith(fontSize: 11.5)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Divider(height: 1, color: AppColors.divider),
                          ),
                          if ((a.description ?? '').isNotEmpty)
                            Text(a.description!,
                                style: AppText.body.copyWith(
                                    fontWeight: FontWeight.w700, fontSize: 16.5)),
                          const SizedBox(height: 14),
                          _FadedBody(text: _bodyText()),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(Radii.card),
                            ),
                            child: Row(
                              children: [
                                const AppIcon(AppIcons.document,
                                    size: 18, color: AppColors.secondary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'This is a preview provided by ${a.sourceName}. '
                                    'Read the full story on their website.',
                                    style: AppText.caption,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: AppIcons.arrowLeft,
                    onPhoto: true,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  CircleIconButton(
                    icon: saved ? AppIcons.bookmarkFilled : AppIcons.bookmark,
                    onPhoto: true,
                    tooltip: saved ? 'Remove bookmark' : 'Save story',
                    onTap: () => context.read<AppState>().toggleBookmark(a),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: AppIcons.share,
                    onPhoto: true,
                    tooltip: 'Share',
                    onTap: () => ArticleActions.share(context, a),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Glass(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: saved ? 'Remove bookmark' : 'Save story',
                          onPressed: () =>
                              context.read<AppState>().toggleBookmark(a),
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: AppIcon(
                              saved ? AppIcons.bookmarkFilled : AppIcons.bookmark,
                              key: ValueKey(saved),
                              size: 20,
                              color: saved ? AppColors.accent : AppColors.ink,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Share',
                          onPressed: () => ArticleActions.share(context, a),
                          icon: const AppIcon(AppIcons.share, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Text size',
                          onPressed: () => ArticleActions.showTextSize(context),
                          icon: const AppIcon(AppIcons.textSize, size: 20),
                        ),
                        const Spacer(),
                        PrimaryButton(
                          label: 'Read full story',
                          trailingIconData: Icons.open_in_new_rounded,
                          expand: false,
                          height: 42,
                          onPressed: _readFull,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _bodyText() {
    final content = a.cleanContent;
    if (content.isNotEmpty && content != a.description) return content;
    return a.description ?? 'Open the full story to keep reading.';
  }
}

class _FadedBody extends StatelessWidget {
  const _FadedBody({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.black, Colors.black, Color(0x33000000)],
        stops: [0, 0.55, 1],
      ).createShader(r),
      child: Text(text,
          style: AppText.body.copyWith(fontSize: 15.5, height: 1.55)),
    );
  }
}
