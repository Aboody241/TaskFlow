import 'package:flutter/material.dart';

/// Bottom prompt with a tapable action link (e.g. "Don't have an account? Sign Up Here").
class AuthFooter extends StatelessWidget {
  const AuthFooter({
    required this.promptText,
    required this.actionText,
    required this.onActionTap,
    this.actionKey,
    super.key,
  });

  final String promptText;
  final String actionText;
  final VoidCallback onActionTap;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            promptText,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF475467),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            key: actionKey,
            onTap: onActionTap,
            child: Text(
              actionText,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7A5AF8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
