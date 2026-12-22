import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

enum GlassStyle {
  frosted(Color(0x99FFFFFF), 28),

  clear(Color(0x24FFFFFF), 12),

  blur(Color(0x59FFFFFF), 40);

  const GlassStyle(this.tint, this.sigma);
  final Color tint;
  final double sigma;
}

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.style = GlassStyle.frosted,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.border = true,
    this.shadow = true,
  });

  final Widget child;
  final GlassStyle style;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool border;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final reduce = context.select<AppState, bool>((s) => s.reduceTransparency);
    final decoration = BoxDecoration(
      color: reduce
          ? (style == GlassStyle.clear ? const Color(0xE60E1116) : Colors.white)
          : style.tint,
      borderRadius: borderRadius,
      border: border
          ? Border.all(color: Colors.white.withValues(alpha: 0.55), width: 0.8)
          : null,
      boxShadow: shadow
          ? const [
              BoxShadow(
                  color: Color(0x140E1116),
                  blurRadius: 24,
                  offset: Offset(0, 8)),
            ]
          : null,
    );
    final content = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );
    if (reduce) return content;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: style.sigma / 2, sigmaY: style.sigma / 2),
        child: content,
      ),
    );
  }
}
