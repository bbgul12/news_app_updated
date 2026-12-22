import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_text.dart';
import '../../data/models/article.dart';
import '../../state/app_state.dart';

abstract final class ArticleActions {
  static Future<void> share(BuildContext context, Article a) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: '${a.title}\n${a.url}', subject: a.title),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sharing is not available here.')));
      }
    }
  }

  static Future<bool> openExternal(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    var ok = false;
    if (uri != null) {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication)
          .catchError((_) => false);
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the link.')));
    }
    return ok;
  }

  static void showTextSize(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF7F8FA),
      builder: (context) => Consumer<AppState>(
        builder: (context, s, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Text size', style: AppText.headline),
                Slider(
                  value: s.textScale,
                  min: 0.85,
                  max: 1.3,
                  divisions: 3,
                  onChanged: s.setTextScale,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Small', style: AppText.caption),
                    Text('Large', style: AppText.caption),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
