import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/news_source.dart';
import '../../data/services/news_api_service.dart';
import '../../state/app_state.dart';
import '../../state/feed_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/feed_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/state_views.dart';

class SourcePageScreen extends StatefulWidget {
  const SourcePageScreen({super.key, required this.source});
  final NewsSource source;

  @override
  State<SourcePageScreen> createState() => _SourcePageScreenState();
}

class _SourcePageScreenState extends State<SourcePageScreen> {
  late final FeedController _feed;

  @override
  void initState() {
    super.initState();
    final api = context.read<NewsApiService>();
    final s = widget.source;
    _feed = FeedController((page, cacheOnly) => api.everything(
          query: '',
          sources: s.id,
          category: s.category,
          page: page,
          cacheOnly: cacheOnly,
        ));
  }

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.source;
    final following =
        context.select<AppState, bool>((st) => st.isFollowing(s.id));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 1100,
          child: FeedView(
            controller: _feed,
            emptyBuilder: (_) => const EmptyStateView(
              icon: AppIcons.document,
              title: 'No recent stories',
              message: 'This source has not published anything new lately.',
            ),
            headerSlivers: [
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(left: 8, top: 4),
                  child: Align(
                      alignment: Alignment.centerLeft, child: BackArrow()),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(Radii.hero),
                    ),
                    child: Row(
                      children: [
                        Monogram(s.initials, size: 52),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name,
                                  style: AppText.headline.copyWith(fontSize: 20)),
                              if (s.description.isNotEmpty)
                                Text(s.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.caption),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FollowButton(
                          following: following,
                          onTap: () =>
                              context.read<AppState>().toggleFollow(s.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                    child: SectionHeader('Latest from ${s.name}')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
