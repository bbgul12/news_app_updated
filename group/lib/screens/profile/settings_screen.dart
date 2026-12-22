import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/layout.dart';

Future<void> confirmLogout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text('Log out?', style: AppText.headline),
      content: Text('Your bookmarks and preferences stay on this device.',
          style: AppText.secondary),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out',
                style: TextStyle(color: AppColors.accent))),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  await context.read<AppState>().logOut();
  AppRoutes.tabIndex.value = 0;
  if (context.mounted) {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final country = context.select<AppState, String>((s) => s.country.label);
    void go(String r) => Navigator.of(context).pushNamed(r);

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Settings'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    const SectionHeader('Preferences'),
                    SettingsGroup(children: [
                      SettingsTile(
                          label: 'Appearance',
                          onTap: () => go(AppRoutes.appearance)),
                      SettingsTile(
                          label: 'Region',
                          value: country,
                          onTap: () => go(AppRoutes.region)),
                      SettingsTile(
                          label: 'Notifications',
                          onTap: () => go(AppRoutes.notifications)),
                      SettingsTile(
                          label: 'My interests',
                          onTap: () => go(AppRoutes.myInterests)),
                    ]),
                    const SizedBox(height: 12),
                    const SectionHeader('Account'),
                    SettingsGroup(children: [
                      SettingsTile(
                        label: 'Log out',
                        labelColor: AppColors.accent,
                        showChevron: false,
                        onTap: () => confirmLogout(context),
                      ),
                    ]),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text('News 1.0.0 · Powered by NewsAPI.org',
                    textAlign: TextAlign.center, style: AppText.caption),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
