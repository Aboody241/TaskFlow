import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Floating rounded badge displaying the security lock shield icon.
class AuthLockBadge extends StatelessWidget {
  const AuthLockBadge({
    this.size = 100.0,
    this.iconSize = 44.0,
    super.key,
  });

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF7A5AF8),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7A5AF8).withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        'assets/auth/lockicon.svg',
        width: iconSize,
        height: iconSize,
      ),
    );
  }
}

