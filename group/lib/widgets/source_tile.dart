import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_text.dart';
import '../data/models/news_source.dart';
import '../routes.dart';
import '../state/app_state.dart';
import 'article_cards.dart';
import 'buttons.dart';
import 'chips.dart';
import 'layout.dart';

class SourceTile extends StatelessWidget {
  const SourceTile(this.source, {super.key, this.showCategory = true});

  final NewsSource source;
  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final following =
        context.select<AppState, bool>((s) => s.isFollowing(source.id));
    return PressableCard(
      onTap: () =>
          Navigator.of(context).pushNamed(AppRoutes.source, arguments: source),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        child: Row(
          children: [
            Monogram(source.initials, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(source.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.fieldLabel.copyWith(fontSize: 13.5)),
                  if (source.description.isNotEmpty)
                    Text(source.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(fontSize: 11)),
                  if (showCategory) ...[
                    const SizedBox(height: 2),
                    CategoryLabel(source.category),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            FollowButton(
              following: following,
              onTap: () => context.read<AppState>().toggleFollow(source.id),
            ),
          ],
        ),
      ),
    );
  }
}
