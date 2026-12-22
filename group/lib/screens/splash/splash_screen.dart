import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      final next = AppRoutes.entryRoute(context.read<AppState>());
      Navigator.of(context).pushReplacementNamed(next);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logo = CurvedAnimation(
        parent: _c, curve: const Interval(0, 0.6, curve: Curves.easeOutBack));
    final tagline = CurvedAnimation(
        parent: _c, curve: const Interval(0.4, 1, curve: Curves.easeOut));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Stack(
              children: [
                _blob(const Alignment(-1.1, -0.55), 260, _c.value),
                _blob(const Alignment(1.2, 0.75), 300, 1 - _c.value),
              ],
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: Tween(begin: 0.85, end: 1.0).animate(logo),
                  child: FadeTransition(
                      opacity: logo, child: const NewsLogo(size: 40)),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: tagline,
                  child: SlideTransition(
                    position: Tween(
                            begin: const Offset(0, 0.6), end: Offset.zero)
                        .animate(tagline),
                    child: Text('Only what matters.',
                        style: AppText.secondary.copyWith(fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(Alignment a, double size, double t) => Align(
        alignment: Alignment(a.x, a.y + t * 0.05),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: AppColors.divider,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
}
