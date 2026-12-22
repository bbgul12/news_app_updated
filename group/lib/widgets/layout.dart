import 'package:flutter/material.dart';

import '../core/assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import 'app_icon.dart';
import 'buttons.dart';

abstract final class Breakpoints {
  static const tablet = 720.0;
  static const desktop = 1100.0;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet;

  static int columns(double width) =>
      width >= desktop ? 3 : (width >= tablet ? 2 : 1);
}

class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 640});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.showBack = true,
    this.actions = const [],
    this.large = false,
    this.subtitle,
    this.onBack,
  });

  final String title;
  final bool showBack;
  final List<Widget> actions;
  final bool large;
  final String? subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBack && canPop) ...[
                BackArrow(onTap: onBack),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: large ? AppText.display.copyWith(fontSize: 30) : AppText.title.copyWith(fontSize: 22),
                ),
              ),
              ...actions,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: AppText.secondary.copyWith(fontSize: 13)),
          ],
        ],
      ),
    );
  }
}

class BackArrow extends StatelessWidget {
  const BackArrow({super.key, this.onTap, this.color = AppColors.ink});
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Back',
        visualDensity: VisualDensity.compact,
        onPressed: onTap ?? () => Navigator.of(context).maybePop(),
        icon: AppIcon(AppIcons.arrowLeft, size: 22, color: color),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Expanded(
              child: Text(title, style: AppText.headline.copyWith(fontSize: 19))),
          if (actionLabel != null) TextLink(actionLabel!, onTap: onAction),
        ],
      ),
    );
  }
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              const Divider(
                  height: 1, thickness: 1, indent: 14, endIndent: 14,
                  color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.label,
    this.value,
    this.onTap,
    this.trailing,
    this.labelColor,
    this.showChevron = true,
    this.subtitle,
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? labelColor;
  final bool showChevron;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppText.secondary.copyWith(
                          color: labelColor ?? AppColors.ink, fontSize: 14)),
                  if (subtitle != null)
                    Text(subtitle!, style: AppText.caption.copyWith(fontSize: 11)),
                ],
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(value!, style: AppText.caption),
              ),
            if (trailing != null)
              trailing!
            else if (showChevron && onTap != null)
              const AppIcon(AppIcons.chevronRight,
                  size: 18, color: AppColors.secondary),
          ],
        ),
      ),
    );
  }
}

class ToggleTile extends StatelessWidget {
  const ToggleTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      label: label,
      subtitle: subtitle,
      onTap: () => onChanged(!value),
      trailing: SizedBox(
        height: 24,
        child: FittedBox(
          child: Switch(value: value, onChanged: onChanged),
        ),
      ),
    );
  }
}

class Monogram extends StatelessWidget {
  const Monogram(this.text,
      {super.key, this.size = 36, this.color = const Color(0xFFE9EBEF)});
  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        text,
        style: AppText.headline.copyWith(fontSize: size * 0.36, height: 1),
      ),
    );
  }
}

class FadeInItem extends StatelessWidget {
  const FadeInItem({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = (index.clamp(0, 8)) * 45;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + delay),
      curve: Interval(delay / (380 + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 16), child: child),
      ),
      child: child,
    );
  }
}

class BottomActionPanel extends StatelessWidget {
  const BottomActionPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(Radii.hero),
          boxShadow: const [
            BoxShadow(
                color: Color(0x140E1116), blurRadius: 24, offset: Offset(0, 8)),
          ],
        ),
        child: child,
      ),
    );
  }
}
