import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class ProfileCardContainer extends StatelessWidget {
  const ProfileCardContainer({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardNeutralOf(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
