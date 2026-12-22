import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/article.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/layout.dart';
import '../../widgets/state_views.dart';
import '../shell/main_shell.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  void _remove(BuildContext context, Article a) {
    final state = context.read<AppState>();
    final index = state.bookmarks.indexWhere((b) => b.url == a.url);
    state.removeBookmark(a);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Removed from bookmarks'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () => state.restoreBookmark(a, index),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.watch<AppState>().bookmarks;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeader(
                title: 'Bookmarks',
                large: true,
                showBack: false,
                subtitle: bookmarks.isEmpty
                    ? null
                    : '${bookmarks.length} saved ${bookmarks.length == 1 ? 'story' : 'stories'}',
                actions: [
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.history),
                    icon: const AppIcon(AppIcons.history,
                        size: 15, color: AppColors.accent),
                    label: Text('History',
                        style: AppText.fieldLabel
                            .copyWith(color: AppColors.accent)),
                  ),
                ],
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: bookmarks.isEmpty
                      ? Padding(
                          key: const ValueKey('empty'),
                          padding: const EdgeInsets.only(
                              bottom: MainShell.navBarSpace),
                          child: EmptyStateView(
                            icon: AppIcons.bookmark,
                            title: 'No saved stories yet',
                            message:
                                'Tap the bookmark icon on any story to read it later.',
                            primaryLabel: 'Browse news',
                            onPrimary: () => AppRoutes.goToTab(context, 0),
                          ),
                        )
                      : ListView.separated(
                          key: const ValueKey('list'),
                          padding: const EdgeInsets.fromLTRB(
                              16, 8, 16, MainShell.navBarSpace + 16),
                          itemCount: bookmarks.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final a = bookmarks[i];
                            return Dismissible(
                              key: ValueKey('bm-${a.url}'),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _remove(context, a),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 22),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius:
                                      BorderRadius.circular(Radii.card),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const AppIcon(AppIcons.trash,
                                        size: 18, color: Colors.white),
                                    const SizedBox(height: 4),
                                    Text('Remove',
                                        style: AppText.caption.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              child: FadeInItem(
                                index: i,
                                child: ArticleListTile(
                                  a,
                                  trailing: IconButton(
                                    tooltip: 'Remove bookmark',
                                    onPressed: () => _remove(context, a),
                                    icon: const AppIcon(AppIcons.bookmarkFilled,
                                        size: 20, color: AppColors.accent),
                                  ),
                                ),
                              ),
                            );
                          },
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
