import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders the hero graphic using the vector SVG assets provided in Figma.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({required this.svgPath, super.key});

  final String svgPath;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SvgPicture.asset(
          svgPath,
          fit: BoxFit.contain,
          alignment: Alignment.topCenter,
          width: constraints.maxWidth,
          height: constraints.maxHeight,
        );
      },
    );
  }
}
