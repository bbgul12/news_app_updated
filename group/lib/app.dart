import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'routes.dart';
import 'state/app_state.dart';

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textScale = context.select<AppState, double>((s) => s.textScale);
    return MaterialApp(
      title: 'News.',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final base = mq.textScaler.scale(1).clamp(0.8, 1.6);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(base * textScale)),
          child: child!,
        );
      },
    );
  }
}
