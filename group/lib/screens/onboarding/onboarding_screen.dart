import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/glass.dart';

class _Slide {
  const _Slide(this.image, this.title);
  final String image;
  final String title;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = [
    _Slide(AppImages.onboardingCity, 'All the news\nin one place.'),
    _Slide(AppImages.onboardingNewspaper, 'Save stories.\nRead them later.'),
  ];

  final _controller = PageController();
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _page = _controller.page ?? 0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _index => _page.round();
  bool get _isLast => _index == _slides.length - 1;

  Future<void> _finish() async {
    await context.read<AppState>().completeOnboarding();
    if (!mounted) return;
    final next = AppRoutes.entryRoute(context.read<AppState>());
    Navigator.of(context).pushReplacementNamed(next);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic);
    }
  }

  void _back() => _controller.previousPage(
      duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      itemBuilder: (context, i) => _SlideView(
                        slide: _slides[i],
                        offset: _page - i,
                      ),
                    ),
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Glass(
                        style: GlassStyle.clear,
                        shadow: false,
                        borderRadius: BorderRadius.circular(Radii.pill),
                        child: InkWell(
                          onTap: _finish,
                          borderRadius: BorderRadius.circular(Radii.pill),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 7),
                            child: Text('Skip',
                                style: AppText.fieldLabel.copyWith(
                                    color: Colors.white, fontSize: 12)),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Glass(
                        style: GlassStyle.blur,
                        borderRadius: BorderRadius.circular(24),
                        padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Dots(count: _slides.length, page: _page),
                            const SizedBox(height: 14),
                            PrimaryButton(
                              label: _isLast ? 'Get started' : 'Next',
                              onPressed: _next,
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              child: _index > 0
                                  ? TextButton(
                                      onPressed: _back,
                                      child: Text('Back',
                                          style: AppText.fieldLabel),
                                    )
                                  : const SizedBox(height: 6, width: double.infinity),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.offset});
  final _Slide slide;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.translate(
          offset: Offset(offset * 120, 0),
          child: Transform.scale(
            scale: 1.15,
            child: Image.asset(slide.image, fit: BoxFit.cover),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0x00000000), Color(0x990E1116)],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 190,
          child: Opacity(
            opacity: (1 - offset.abs() * 1.4).clamp(0, 1),
            child: Text(
              slide.title,
              style: AppText.display.copyWith(
                  color: Colors.white, fontSize: 30, height: 1.18),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.page});
  final int count;
  final double page;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final t = (1 - (page - i).abs()).clamp(0.0, 1.0);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 6 + 10 * t,
          height: 6,
          decoration: BoxDecoration(
            color: Color.lerp(AppColors.muted, AppColors.ink, t),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
