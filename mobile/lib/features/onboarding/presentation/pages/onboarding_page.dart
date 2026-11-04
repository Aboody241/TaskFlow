import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/onboarding/domain/models/onboarding_item.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_action_buttons.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_illustration.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';

/// Full onboarding flow recreating the Figma design screens with high-performance animations.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  static const List<OnboardingItem> items = [
    OnboardingItem(
      svgPath: 'assets/onboarding/components/onboarding1.svg',
      title: 'Welcome to Workmate!',
      subtitle:
          'Make Smart Decisions! Set clear timelines for projects and celebrate your achievements!',
      primaryButtonText: 'Next',
      secondaryButtonText: 'Skip',
      showIndicator: true,
    ),
    OnboardingItem(
      svgPath: 'assets/onboarding/components/onboarding2.svg',
      title: 'Manage Stress Effectively',
      subtitle:
          'Stay Balanced! Track your workload and maintain a healthy stress level with ease.',
      primaryButtonText: 'Next',
      secondaryButtonText: 'Skip',
      showIndicator: true,
    ),
    OnboardingItem(
      svgPath: 'assets/onboarding/components/onboarding3.svg',
      title: 'Plan for Success',
      subtitle:
          'Your Journey Starts Here! Earn achievement badges as you conquer your tasks. Let\'s get started!',
      primaryButtonText: 'Next',
      secondaryButtonText: 'Skip',
      showIndicator: true,
    ),
    OnboardingItem(
      svgPath: 'assets/onboarding/components/onboarding4.svg',
      title: 'Navigate Your Work Journey\nEfficient & Easy',
      subtitle: 'Increase your work management & career development radically',
      primaryButtonText: 'Sign In',
      secondaryButtonText: 'Sign Up',
      showIndicator: false,
    ),
  ];

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    // Warm up the SVG picture cache upfront as fallback
    for (final item in OnboardingPage.items) {
      unawaited(vg.loadPicture(SvgAssetLoader(item.svgPath), null));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-cache all slide textures into GPU memory so transitions run at 120 FPS
    for (final item in OnboardingPage.items) {
      precacheImage(AssetImage(item.effectiveImagePath), context);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  void _onNext() {
    final current = _currentIndexNotifier.value;
    if (current < OnboardingPage.items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _onSkipOrSignUp() {
    final current = _currentIndexNotifier.value;
    if (current < OnboardingPage.items.length - 1) {
      _pageController.animateToPage(
        OnboardingPage.items.length - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.push(AppRoutes.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Illustration + Text inside PageView with hardware layer caching
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: OnboardingPage.items.length,
              physics: const ClampingScrollPhysics(),
              onPageChanged: (index) {
                _currentIndexNotifier.value = index;
              },
              itemBuilder: (context, index) {
                return _OnboardingSlideView(
                  key: ValueKey('slide_$index'),
                  item: OnboardingPage.items[index],
                  index: index,
                );
              },
            ),
          ),
          // Isolated Bottom Navigation Area listening to index changes without rebuilding PageView
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32.0, 0, 32.0, 16.0),
              child: ValueListenableBuilder<int>(
                valueListenable: _currentIndexNotifier,
                builder: (context, currentIndex, _) {
                  final item = OnboardingPage.items[currentIndex];
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: item.showIndicator
                            ? OnboardingPageIndicator(
                                key: const ValueKey('indicator'),
                                currentIndex: currentIndex,
                                totalCount: 3,
                              )
                            : const SizedBox(
                                key: ValueKey('empty_indicator'),
                                height: 4,
                              ),
                      ),
                      const SizedBox(height: 24),
                      OnboardingActionButtons(
                        primaryText: item.primaryButtonText,
                        secondaryText: item.secondaryButtonText,
                        onPrimaryTap: _onNext,
                        onSecondaryTap: _onSkipOrSignUp,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide view maintaining keep-alive state and a dedicated GPU repaint boundary.
class _OnboardingSlideView extends StatefulWidget {
  const _OnboardingSlideView({
    required this.item,
    required this.index,
    super.key,
  });

  final OnboardingItem item;
  final int index;

  @override
  State<_OnboardingSlideView> createState() => _OnboardingSlideViewState();
}

class _OnboardingSlideViewState extends State<_OnboardingSlideView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(
      child: Column(
        children: [
          Expanded(
            child: OnboardingIllustration(
              svgPath: widget.item.svgPath,
              imagePath: widget.item.effectiveImagePath,
              slideIndex: widget.index,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Text(
                  widget.item.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.25,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.item.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
