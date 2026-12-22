import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../data/models/article.dart';

class ArticleImage extends StatelessWidget {
  const ArticleImage(
    this.article, {
    super.key,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final Article article;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(
      article.fallbackImage,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
    );
    if (!article.hasImage) return fallback;

    return Image.network(
      article.imageUrl!,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      frameBuilder: (context, child, frame, sync) {
        if (sync) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const ColoredBox(color: AppColors.skeleton),
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}
