import 'package:flutter/material.dart';

/// Centered text divider with hairline lines for separating auth sections.
class AuthDivider extends StatelessWidget {
  const AuthDivider({
    this.text = 'OR',
    super.key,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: Color(0xFFE4E7EC),
            thickness: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF98A2B3),
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: Color(0xFFE4E7EC),
            thickness: 1,
          ),
        ),
      ],
    );
  }
}

