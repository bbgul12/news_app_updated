import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

class NewsLogo extends StatelessWidget {
  const NewsLogo({super.key, this.size = 30, this.color = AppColors.ink});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'News',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('News',
              style: AppText.display
                  .copyWith(fontSize: size, height: 1, color: color)),
          Padding(
            padding: EdgeInsets.only(left: size * 0.06, bottom: size * 0.08),
            child: Container(
              width: size * 0.17,
              height: size * 0.17,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
