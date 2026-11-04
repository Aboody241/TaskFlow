import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/onboarding/domain/models/onboarding_item.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_action_buttons.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_illustration.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';

/// Full onboarding flow recreating the Figma design screens.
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
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentIndex < OnboardingPage.items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      // Final slide "Sign In"
      context.go(AppRoutes.login);
    }
  }

  void _onSkipOrSignUp() {
    if (_currentIndex < OnboardingPage.items.length - 1) {
      // Skip directly to the final slide
      _pageController.animateToPage(
        OnboardingPage.items.length - 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      // Final slide "Sign Up"
      context.push(AppRoutes.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Set status bar to light icons since top illustration has a purple gradient
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    final currentItem = OnboardingPage.items[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Illustration + Text inside PageView for smooth swiping
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: OnboardingPage.items.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                final item = OnboardingPage.items[index];
                return Column(
                  children: [
                    Expanded(
                      child: OnboardingIllustration(svgPath: item.svgPath),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 12),
                          Text(
                            item.title,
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
                            item.subtitle,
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
                );
              },
            ),
          ),
          // Persistent Bottom Navigation Area (Indicator & Action Buttons)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32.0, 0, 32.0, 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: currentItem.showIndicator
                        ? OnboardingPageIndicator(
                            key: const ValueKey('indicator'),
                            currentIndex: _currentIndex,
                            totalCount: 3,
                          )
                        : const SizedBox(
                            key: ValueKey('empty_indicator'),
                            height: 4,
                          ),
                  ),
                  const SizedBox(height: 24),
                  OnboardingActionButtons(
                    primaryText: currentItem.primaryButtonText,
                    secondaryText: currentItem.secondaryButtonText,
                    onPrimaryTap: _onNext,
                    onSecondaryTap: _onSkipOrSignUp,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
