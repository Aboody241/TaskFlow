import 'package:equatable/equatable.dart';

/// Data representation for an onboarding slide.
class OnboardingItem extends Equatable {
  const OnboardingItem({
    required this.svgPath,
    this.imagePath,
    required this.title,
    required this.subtitle,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    this.showIndicator = true,
  });

  final String svgPath;
  final String? imagePath;
  final String title;
  final String subtitle;
  final String primaryButtonText;
  final String secondaryButtonText;
  final bool showIndicator;

  String get effectiveImagePath =>
      imagePath ?? svgPath.replaceAll('.svg', '.png');

  @override
  List<Object?> get props => [
    svgPath,
    imagePath,
    title,
    subtitle,
    primaryButtonText,
    secondaryButtonText,
    showIndicator,
  ];
}
