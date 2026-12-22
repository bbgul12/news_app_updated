import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/article.dart';
import '../../data/services/news_api_service.dart';
import '../../state/app_state.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../../widgets/state_views.dart';

class ArticleUnavailableScreen extends StatefulWidget {
  const ArticleUnavailableScreen({super.key, this.article});
  final Article? article;

  @override
  State<ArticleUnavailableScreen> createState() =>
      _ArticleUnavailableScreenState();
}

class _ArticleUnavailableScreenState extends State<ArticleUnavailableScreen> {
  late final Future<List<Article>> _related = _loadRelated();

  Future<List<Article>> _loadRelated() async {
    final api = context.read<NewsApiService>();
    final country = context.read<AppState>().country.code;
    final category = widget.article?.category;
    try {
      final page = await api.topHeadlines(
          country: country, category: category, pageSize: 6);
      return page.articles
          .where((a) => a.url != widget.article?.url)
          .take(3)
          .toList();
    } catch (_) {
      if (!mounted) return [];
      return context.read<AppState>().bookmarks.take(3).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 70, 16, 24),
            children: [
              const Center(child: IconBubble(AppIcons.document)),
              const SizedBox(height: 18),
              Text('This story is no longer available',
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(fontSize: 19)),
              const SizedBox(height: 8),
              Text('The source may have removed it or moved it.',
                  textAlign: TextAlign.center, style: AppText.secondary),
              const SizedBox(height: 18),
              PrimaryButton(
                  label: 'Go back',
                  onPressed: () => Navigator.of(context).maybePop()),
              const SizedBox(height: 28),
              FutureBuilder<List<Article>>(
                future: _related,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Shimmer(
                      child: Column(children: [
                        SkeletonBox(height: 70, radius: 16),
                        SizedBox(height: 8),
                        SkeletonBox(height: 70, radius: 16),
                      ]),
                    );
                  }
                  final list = snap.data ?? const [];
                  if (list.isEmpty) return const SizedBox();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader('Related stories'),
                      for (final (i, a) in list.indexed) ...[
                        FadeInItem(index: i, child: CompactArticleRow(a)),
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
    );
  }
}
