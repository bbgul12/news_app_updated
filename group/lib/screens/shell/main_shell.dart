import 'package:flutter/material.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../routes.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/glass.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../discover/discover_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _tabs = [
    (AppIcons.home, 'Home'),
    (AppIcons.compass, 'Discover'),
    (AppIcons.bookmark, 'Bookmarks'),
    (AppIcons.user, 'Profile'),
  ];

  static const _pages = [
    HomeScreen(),
    DiscoverScreen(),
    BookmarksScreen(),
    ProfileScreen(),
  ];

  static const navBarSpace = 96.0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppRoutes.tabIndex,
      builder: (context, index, _) {
        final wide = MediaQuery.sizeOf(context).width >= 900;
        final body = Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < _pages.length; i++)
              IgnorePointer(
                ignoring: i != index,
                child: AnimatedOpacity(
                  opacity: i == index ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  child: TickerMode(
                    enabled: i == index,
                    child: HeroMode(enabled: i == index, child: _pages[i]),
                  ),
                ),
              ),
          ],
        );

        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                _SideRail(index: index),
                const VerticalDivider(width: 1, color: AppColors.divider),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          extendBody: true,
          body: body,
          bottomNavigationBar: _FloatingNavBar(index: index),
        );
      },
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Glass(
            borderRadius: BorderRadius.circular(Radii.pill),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              children: [
                for (var i = 0; i < MainShell._tabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: MainShell._tabs[i].$1,
                      label: MainShell._tabs[i].$2,
                      selected: i == index,
                      onTap: () => AppRoutes.tabIndex.value = i,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.ink;
    final filledIcon =
        selected && icon == AppIcons.bookmark ? AppIcons.bookmarkFilled : icon;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.pill),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: 0.85) : Colors.transparent,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.1 : 1,
                duration: const Duration(milliseconds: 250),
                child: AppIcon(filledIcon, size: 20, color: color),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: AppText.caption.copyWith(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      backgroundColor: AppColors.surface,
      selectedIndex: index,
      onDestinationSelected: (i) => AppRoutes.tabIndex.value = i,
      labelType: NavigationRailLabelType.all,
      indicatorColor: const Color(0x14C8102E),
      selectedLabelTextStyle: AppText.caption
          .copyWith(color: AppColors.accent, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: AppText.caption.copyWith(color: AppColors.ink),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text('N.', style: AppText.title),
      ),
      destinations: [
        for (final t in MainShell._tabs)
          NavigationRailDestination(
            icon: AppIcon(t.$1, size: 22),
            selectedIcon: AppIcon(
                t.$1 == AppIcons.bookmark ? AppIcons.bookmarkFilled : t.$1,
                size: 22,
                color: AppColors.accent),
            label: Text(t.$2),
          ),
      ],
    );
  }
}
