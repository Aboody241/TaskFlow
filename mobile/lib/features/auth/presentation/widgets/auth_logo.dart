import 'package:flutter/material.dart';

/// Renders the official brand logo (with Taskiy text).
class AuthLogo extends StatelessWidget {
  const AuthLogo({
    this.height = 96.0,
    this.width,
    super.key,
  });

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logos/full_logo.png',
      height: height,
      width: width,
      fit: BoxFit.contain,
    );
  }
}

