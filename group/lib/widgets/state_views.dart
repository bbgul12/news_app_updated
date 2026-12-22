import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/assets.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../data/services/news_exception.dart';
import 'app_icon.dart';
import 'buttons.dart';

class IconBubble extends StatelessWidget {
  const IconBubble(this.icon, {super.key, this.size = 72});
  final String icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Color(0x140E1116), blurRadius: 24, offset: Offset(0, 8)),
          ],
        ),
        child: Center(child: AppIcon(icon, size: size * 0.32)),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.bullets = const [],
    this.footer,
  });

  final String icon;
  final String title;
  final String? message;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final List<String> bullets;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBubble(icon),
              const SizedBox(height: 18),
              Text(title,
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(fontSize: 19)),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!,
                    textAlign: TextAlign.center, style: AppText.secondary),
              ],
              if (bullets.isNotEmpty) ...[
                const SizedBox(height: 14),
                for (final b in bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('•  $b', style: AppText.secondary),
                  ),
              ],
              if (primaryLabel != null) ...[
                const SizedBox(height: 18),
                PrimaryButton(label: primaryLabel!, onPressed: onPrimary),
              ],
              if (secondaryLabel != null) ...[
                const SizedBox(height: 12),
                SecondaryButton(
                    label: secondaryLabel!,
                    onPressed: onSecondary,
                    expand: primaryLabel != null),
              ],
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.error,
    required this.onRetry,
    this.onShowCached,
    this.onViewSaved,
  });

  final NewsException error;
  final VoidCallback onRetry;

  final VoidCallback? onShowCached;

  final VoidCallback? onViewSaved;

  @override
  Widget build(BuildContext context) {
    final offline = error.isOffline;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Opacity(opacity: 0.7, child: const FeedSkeleton(animate: false)),
          ),
        ),
        Container(color: AppColors.background.withValues(alpha: 0.55)),
        Center(
          child: SingleChildScrollView(
            child: EmptyStateView(
              icon: offline ? AppIcons.wifiOff : AppIcons.alert,
              title: error.title,
              message: error.description,
              primaryLabel: offline ? 'Try again' : 'Retry',
              onPrimary: onRetry,
              secondaryLabel: offline && onViewSaved != null
                  ? 'View saved stories'
                  : null,
              onSecondary: onViewSaved,
              footer: Column(
                children: [
                  if (error.hasCache && onShowCached != null) ...[
                    const SizedBox(height: 16),
                    TextLink('Show last loaded stories',
                        onTap: onShowCached, size: 14),
                  ],
                  if (!offline) ...[
                    const SizedBox(height: 10),
                    Text(error.code,
                        style: AppText.caption.copyWith(color: AppColors.muted)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class InlineError extends StatelessWidget {
  const InlineError({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIcon(AppIcons.alert, size: 16, color: AppColors.error),
          const SizedBox(width: 8),
          Flexible(
            child: Text(message,
                style: AppText.caption.copyWith(color: AppColors.error)),
          ),
          const SizedBox(width: 8),
          TextLink('Retry', onTap: onRetry),
        ],
      ),
    );
  }
}

class CachedBanner extends StatelessWidget {
  const CachedBanner({super.key, required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5D9A8)),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.clock, size: 16, color: Color(0xFF93370D)),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Showing last loaded stories',
                style: AppText.caption.copyWith(color: const Color(0xFF93370D))),
          ),
          TextLink('Refresh', onTap: onRefresh),
        ],
      ),
    );
  }
}

class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child, this.animate = true});
  final Widget child;
  final bool animate;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value * 3 - 1;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(t - 1, 0),
            end: Alignment(t + 1, 0),
            colors: const [
              AppColors.skeleton,
              Color(0xFFF7F8FA),
              AppColors.skeleton,
            ],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox(
      {super.key, this.width, required this.height, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.skeleton,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

class TileSkeleton extends StatelessWidget {
  const TileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: const Row(
        children: [
          SkeletonBox(width: 84, height: 76, radius: 10),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 70, height: 9),
                SizedBox(height: 8),
                SkeletonBox(height: 12),
                SizedBox(height: 6),
                SkeletonBox(width: 140, height: 12),
                SizedBox(height: 8),
                SkeletonBox(width: 110, height: 9),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton(
      {super.key, this.showHero = true, this.count = 5, this.animate = true});
  final bool showHero;
  final int count;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      animate: animate,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (showHero) ...[
            const SkeletonBox(height: 200, radius: Radii.hero),
            const SizedBox(height: 16),
          ],
          for (var i = 0; i < count; i++) ...[
            const TileSkeleton(),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
