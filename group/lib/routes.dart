import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/models/article.dart';
import 'data/models/news_category.dart';
import 'data/models/news_source.dart';
import 'screens/article/article_screen.dart';
import 'screens/article/article_unavailable_screen.dart';
import 'screens/article/article_webview_screen.dart';
import 'screens/auth/check_email_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/discover/category_feed_screen.dart';
import 'screens/discover/source_page_screen.dart';
import 'screens/discover/sources_screen.dart';
import 'screens/discover/top_headlines_screen.dart';
import 'screens/interests/interests_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/profile/appearance_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/notifications_screen.dart';
import 'screens/profile/reading_history_screen.dart';
import 'screens/profile/region_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/shell/main_shell.dart';
import 'screens/splash/splash_screen.dart';
import 'state/app_state.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgot = '/forgot-password';
  static const checkEmail = '/check-email';
  static const interests = '/interests';
  static const myInterests = '/my-interests';
  static const home = '/home';
  static const category = '/category';
  static const topHeadlines = '/top-headlines';
  static const sources = '/sources';
  static const source = '/source';
  static const search = '/search';
  static const article = '/article';
  static const webView = '/article/web';
  static const unavailable = '/article/unavailable';
  static const history = '/history';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';
  static const appearance = '/settings/appearance';
  static const region = '/settings/region';
  static const notifications = '/settings/notifications';

  static final tabIndex = ValueNotifier<int>(0);

  static Route<dynamic> onGenerateRoute(RouteSettings s) {
    final args = s.arguments;
    final Widget page = switch (s.name) {
      splash => const SplashScreen(),
      onboarding => const OnboardingScreen(),
      login => const LoginScreen(),
      signup => const SignUpScreen(),
      forgot => const ForgotPasswordScreen(),
      checkEmail => CheckEmailScreen(email: args as String? ?? ''),
      interests => const InterestsScreen(),
      myInterests => const InterestsScreen(editing: true),
      home => const MainShell(),
      category => CategoryFeedScreen(category: args as NewsCategory),
      topHeadlines => const TopHeadlinesScreen(),
      sources => const SourcesScreen(),
      source => SourcePageScreen(source: args as NewsSource),
      search => SearchScreen(initialQuery: args as String?),
      article => ArticleScreen(args: args as ArticleArgs),
      webView => ArticleWebViewScreen(article: args as Article),
      unavailable => ArticleUnavailableScreen(article: args as Article?),
      history => const ReadingHistoryScreen(),
      editProfile => const EditProfileScreen(),
      settings => const SettingsScreen(),
      appearance => const AppearanceScreen(),
      region => const RegionScreen(),
      notifications => const NotificationsScreen(),
      _ => const MainShell(),
    };

    if (s.name == splash || s.name == home) {
      return FadeRoute(page: page, settings: s);
    }
    return SlideFadeRoute(page: page, settings: s);
  }

  static void openArticle(BuildContext context, Article a, {String? heroTag}) {
    context.read<AppState>().markRead(a);
    Navigator.of(context).pushNamed(
      article,
      arguments: ArticleArgs(a, heroTag: heroTag ?? 'img-${a.url}-tile'),
    );
  }

  static void goToTab(BuildContext context, int index) {
    tabIndex.value = index;
    Navigator.of(context).popUntil(
        (r) => r.settings.name == home || r.isFirst);
  }

  static String entryRoute(AppState s) {
    if (!s.onboardingDone) return onboarding;
    if (!s.isLoggedIn) return login;
    if (!s.hasInterests) return interests;
    return home;
  }
}

class SlideFadeRoute<T> extends PageRouteBuilder<T> {
  SlideFadeRoute({required Widget page, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (_, _, _) => page,
          transitionsBuilder: (_, animation, secondary, child) {
            final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.08, 0), end: Offset.zero)
                    .animate(curved),
                child: child,
              ),
            );
          },
        );
}

class FadeRoute<T> extends PageRouteBuilder<T> {
  FadeRoute({required Widget page, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, _, _) => page,
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        );
}
