import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/app_colors.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {super.key, this.size = 22, this.color});

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? AppColors.ink;
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 40,
    this.onPhoto = false,
    this.iconColor,
    this.badge = false,
    this.tooltip,
  });

  final String icon;
  final VoidCallback? onTap;
  final double size;
  final bool onPhoto;
  final Color? iconColor;
  final bool badge;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final bg = onPhoto ? Colors.white.withValues(alpha: 0.18) : AppColors.surface;
    final border = onPhoto
        ? Border.all(color: Colors.white.withValues(alpha: 0.45))
        : null;
    Widget button = Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: border,
            boxShadow: onPhoto
                ? null
                : const [
                    BoxShadow(
                        color: Color(0x0F0E1116),
                        blurRadius: 8,
                        offset: Offset(0, 2)),
                  ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppIcon(icon,
                  size: size * 0.5,
                  color: iconColor ?? (onPhoto ? Colors.white : AppColors.ink)),
              if (badge)
                Positioned(
                  top: size * 0.22,
                  right: size * 0.24,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                        color: AppColors.accent, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (tooltip != null) button = Tooltip(message: tooltip!, child: button);
    return Semantics(button: true, label: tooltip, child: button);
  }
}
