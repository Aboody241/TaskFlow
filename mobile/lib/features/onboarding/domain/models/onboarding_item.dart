import 'package:equatable/equatable.dart';

/// Data representation for an onboarding slide.
class OnboardingItem extends Equatable {
  const OnboardingItem({
    required this.svgPath,
    required this.title,
    required this.subtitle,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    this.showIndicator = true,
  });

  final String svgPath;
  final String title;
  final String subtitle;
  final String primaryButtonText;
  final String secondaryButtonText;
  final bool showIndicator;

  @override
  List<Object?> get props => [
    svgPath,
    title,
    subtitle,
    primaryButtonText,
    secondaryButtonText,
    showIndicator,
  ];
}
