import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/article_cards.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../../widgets/state_views.dart';

class ReadingHistoryScreen extends StatelessWidget {
  const ReadingHistoryScreen({super.key});

  String _groupLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return shortDate(d);
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Clear reading history?', style: AppText.headline),
        content: Text('This removes every story from your history.',
            style: AppText.secondary),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Clear',
                  style: TextStyle(color: AppColors.accent))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<AppState>().clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<AppState>().history;
    final groups = <String, List<HistoryEntry>>{};
    for (final h in history) {
      groups.putIfAbsent(_groupLabel(h.readAt), () => []).add(h);
    }

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 760,
          child: Column(
            children: [
              ScreenHeader(
                title: 'Reading history',
                actions: [
                  if (history.isNotEmpty)
                    TextLink('Clear', onTap: () => _confirmClear(context)),
                ],
              ),
              Expanded(
                child: history.isEmpty
                    ? EmptyStateView(
                        icon: AppIcons.history,
                        title: 'Nothing read yet',
                        message: 'Stories you open will show up here.',
                        primaryLabel: 'Browse news',
                        onPrimary: () => AppRoutes.goToTab(context, 0),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          for (final g in groups.entries) ...[
                            SectionHeader(g.key),
                            for (final (i, h) in g.value.indexed) ...[
                              FadeInItem(
                                index: i,
                                child: CompactArticleRow(
                                  h.article,
                                  subtitle: 'Read at ${clockTime(h.readAt)}',
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
