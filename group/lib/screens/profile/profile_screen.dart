import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../shell/main_shell.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final user = s.user;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, MainShell.navBarSpace + 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                        child: Text('Profile',
                            style: AppText.display.copyWith(fontSize: 30))),
                    CircleIconButton(
                      icon: AppIcons.settings,
                      tooltip: 'Settings',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.settings),
                    ),
                  ],
                ),
              ),
              FadeInItem(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(Radii.hero),
                  ),
                  child: Column(
                    children: [
                      Hero(
                        tag: 'avatar',
                        child: Monogram(user?.initials ?? '?',
                            size: 64, color: Color(user?.avatarColor ?? 0xFFE9EBEF)),
                      ),
                      const SizedBox(height: 10),
                      Text(user?.name ?? 'Guest',
                          style: AppText.headline.copyWith(fontSize: 20)),
                      Text(user?.email ?? '', style: AppText.caption),
                      if ((user?.bio ?? '').isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(user!.bio,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption
                                .copyWith(color: AppColors.ink)),
                      ],
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Edit profile',
                        expand: false,
                        height: 38,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.editProfile),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeInItem(
                index: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(Radii.card),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _Stat(value: s.bookmarks.length, label: 'Saved'),
                        const VerticalDivider(color: AppColors.divider),
                        _Stat(value: s.history.length, label: 'Read'),
                        const VerticalDivider(color: AppColors.divider),
                        _Stat(value: s.followedSources.length, label: 'Following'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeInItem(
                index: 2,
                child: SettingsGroup(children: [
                  SettingsTile(
                    label: 'Bookmarks',
                    onTap: () => AppRoutes.tabIndex.value = 2,
                  ),
                  SettingsTile(
                    label: 'Reading history',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.history),
                  ),
                  SettingsTile(
                    label: 'My interests',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.myInterests),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) =>
                Text('$v', style: AppText.headline.copyWith(fontSize: 20)),
          ),
          Text(label, style: AppText.caption.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}
