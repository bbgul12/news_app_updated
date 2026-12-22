import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/news_category.dart';
import '../../state/app_state.dart';
import '../../widgets/layout.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  Future<void> _pickTime(BuildContext context, AppState s) async {
    final n = s.notifications;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
          hour: n.deliveryMinutes ~/ 60, minute: n.deliveryMinutes % 60),
      helpText: 'Daily digest delivery time',
    );
    if (picked != null) {
      s.setNotifications(
          n.copyWith(deliveryMinutes: picked.hour * 60 + picked.minute));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final n = s.notifications;
    void set(NotificationPrefs p) => s.setNotifications(p);

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Notifications'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    SettingsGroup(children: [
                      ToggleTile(
                        label: 'Breaking news',
                        value: n.breaking,
                        onChanged: (v) => set(n.copyWith(breaking: v)),
                      ),
                      ToggleTile(
                        label: 'Daily digest',
                        value: n.dailyDigest,
                        onChanged: (v) => set(n.copyWith(dailyDigest: v)),
                      ),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: n.dailyDigest ? 1 : 0.4,
                        child: SettingsTile(
                          label: 'Delivery time',
                          value: minutesToClock(n.deliveryMinutes),
                          onTap: n.dailyDigest ? () => _pickTime(context, s) : null,
                        ),
                      ),
                      ToggleTile(
                        label: 'Followed sources',
                        value: n.followedSources,
                        onChanged: (v) => set(n.copyWith(followedSources: v)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    const SectionHeader('Categories'),
                    SettingsGroup(children: [
                      for (final c in NewsCategory.values
                          .where((c) => c != NewsCategory.general))
                        ToggleTile(
                          label: c.label,
                          value: n.categories.contains(c),
                          onChanged: (v) {
                            final set0 = {...n.categories};
                            v ? set0.add(c) : set0.remove(c);
                            set(n.copyWith(categories: set0));
                          },
                        ),
                    ]),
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
