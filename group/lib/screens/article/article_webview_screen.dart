import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/article.dart';
import '../../routes.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/article_image.dart';
import '../../widgets/buttons.dart';
import '../../widgets/glass.dart';
import 'article_actions.dart';

class ArticleWebViewScreen extends StatefulWidget {
  const ArticleWebViewScreen({super.key, required this.article});
  final Article article;

  @override
  State<ArticleWebViewScreen> createState() => _ArticleWebViewScreenState();
}

class _ArticleWebViewScreenState extends State<ArticleWebViewScreen> {
  WebViewController? _controller;
  int _progress = 0;
  bool _canBack = false;
  bool _canForward = false;
  late String _url = widget.article.url;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  void initState() {
    super.initState();
    final uri = Uri.tryParse(widget.article.url);
    if (uri == null || !uri.hasScheme) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unavailable());
      return;
    }
    if (_supported) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.white)
        ..setNavigationDelegate(NavigationDelegate(
          onProgress: (p) => mounted ? setState(() => _progress = p) : null,
          onPageStarted: (u) => mounted ? setState(() => _url = u) : null,
          onPageFinished: (_) => _updateNav(),
          onHttpError: (e) {
            final code = e.response?.statusCode ?? 0;
            if ((code == 404 || code == 410) &&
                e.request?.uri.toString() == widget.article.url) {
              _unavailable();
            }
          },
          onWebResourceError: (e) {
            if (e.isForMainFrame ?? false) _showLoadError(e.description);
          },
        ))
        ..loadRequest(uri);
    }
  }

  Future<void> _updateNav() async {
    final c = _controller;
    if (c == null || !mounted) return;
    final back = await c.canGoBack();
    final fwd = await c.canGoForward();
    if (mounted) {
      setState(() {
        _canBack = back;
        _canForward = fwd;
        _progress = 100;
      });
    }
  }

  void _unavailable() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.unavailable,
        arguments: widget.article);
  }

  void _showLoadError(String description) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('The page could not be loaded. Check your connection.'),
      action: SnackBarAction(
        label: 'Retry',
        textColor: Colors.white,
        onPressed: () => _controller?.reload(),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              top: 62,
              child: _controller != null
                  ? WebViewWidget(controller: _controller!)
                  : _ReaderFallback(article: widget.article),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 6,
              child: Glass(
                borderRadius: BorderRadius.circular(Radii.pill),
                child: SizedBox(
                  height: 46,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const AppIcon(AppIcons.close, size: 18),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AppIcon(AppIcons.lock,
                                size: 12, color: AppColors.secondary),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(hostOf(_url),
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.fieldLabel
                                      .copyWith(fontSize: 12.5)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Reload',
                        onPressed: () => _controller?.reload(),
                        icon: const AppIcon(AppIcons.refresh, size: 17),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 56,
              child: AnimatedOpacity(
                opacity: _controller != null && _progress < 100 ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: _progress / 100,
                    minHeight: 2.5,
                    color: AppColors.accent,
                    backgroundColor: AppColors.divider,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                minimum: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Glass(
                      borderRadius: BorderRadius.circular(Radii.pill),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            onPressed: _canBack ? () => _controller!.goBack() : null,
                            icon: AppIcon(AppIcons.arrowLeft,
                                size: 20,
                                color: _canBack ? AppColors.ink : AppColors.muted),
                          ),
                          IconButton(
                            tooltip: 'Forward',
                            onPressed:
                                _canForward ? () => _controller!.goForward() : null,
                            icon: AppIcon(AppIcons.chevronRight,
                                size: 20,
                                color: _canForward
                                    ? AppColors.ink
                                    : AppColors.muted),
                          ),
                          IconButton(
                            tooltip: 'Share',
                            onPressed: () =>
                                ArticleActions.share(context, widget.article),
                            icon: const AppIcon(AppIcons.share, size: 20),
                          ),
                          IconButton(
                            tooltip: 'Open in browser',
                            onPressed: () =>
                                ArticleActions.openExternal(context, _url),
                            icon: const AppIcon(AppIcons.externalLink, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderFallback extends StatelessWidget {
  const _ReaderFallback({required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) {
    final a = article;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.card),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.33, 0.59, 0.11, 0, 0,
                    0.33, 0.59, 0.11, 0, 0,
                    0.33, 0.59, 0.11, 0, 0,
                    0, 0, 0, 1, 0,
                  ]),
                  child: ArticleImage(a),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(a.categoryLabel == 'GENERAL' ? 'TOP STORY' : a.categoryLabel,
                style: AppText.label.copyWith(color: AppColors.secondary)),
            const SizedBox(height: 4),
            Text(a.title, style: AppText.headline.copyWith(fontSize: 21)),
            const SizedBox(height: 6),
            Text(
              [a.sourceName, if (a.publishedAt != null) longDate(a.publishedAt!)]
                  .join(' · '),
              style: AppText.caption,
            ),
            const SizedBox(height: 16),
            Text(a.description ?? '', style: AppText.body),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Open on ${hostOf(a.url)}',
              trailingIconData: Icons.open_in_new_rounded,
              onPressed: () => ArticleActions.openExternal(context, a.url),
            ),
          ],
        ),
      ),
    );
  }
}
