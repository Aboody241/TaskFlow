import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';

/// Sliver delegate for the collapsing purple Profile header and shrinking avatar.
class ProfileSliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  const ProfileSliverHeaderDelegate({
    required this.displayName,
    required this.topPadding,
    required this.canPop,
    required this.entranceAnimation,
  });

  final String displayName;
  final double topPadding;
  final bool canPop;
  final Animation<double> entranceAnimation;

  @override
  double get maxExtent => topPadding + 196.0;

  @override
  double get minExtent => topPadding + 68.0;

  @override
  bool shouldRebuild(covariant ProfileSliverHeaderDelegate oldDelegate) {
    return oldDelegate.displayName != displayName ||
        oldDelegate.topPadding != topPadding ||
        oldDelegate.canPop != canPop ||
        oldDelegate.entranceAnimation != entranceAnimation;
  }

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final shrinkT = (shrinkOffset / range).clamp(0.0, 1.0);
    final reduced = AppMotion.isReduced(context);

    return AnimatedBuilder(
      animation: entranceAnimation,
      builder: (context, _) {
        final enterT = reduced ? 1.0 : entranceAnimation.value;
        final slideT = AppMotion.entranceSlideCurve.transform(enterT);
        final dropY = -28.0 * (1.0 - slideT);
        final baseRadius = lerpDouble(32.0, 22.0, shrinkT)!;
        final animatedBottomRadius = lerpDouble(0.0, baseRadius, slideT)!;

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final avatarSize = lerpDouble(104.0, 34.0, shrinkT)!;
            final avatarLeft = lerpDouble(
              (width - 104.0) / 2,
              width - 20.0 - 34.0,
              shrinkT,
            )!;
            final avatarTop = lerpDouble(
              topPadding + 68.0,
              topPadding + 14.0,
              shrinkT,
            )!;
            final avatarRadius = lerpDouble(28.0, 10.0, shrinkT)!;
            final avatarBorder = lerpDouble(3.0, 1.5, shrinkT)!;
            final avatarFontSize = lerpDouble(44.0, 16.0, shrinkT)!;

            return Transform.translate(
              offset: Offset(0, dropY),
              child: Container(
                width: double.infinity,
                height: constraints.maxHeight,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5F33E1), Color(0xFF7A5AF8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(animatedBottomRadius),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // App bar row
                    Positioned(
                      top: topPadding + 12.0,
                      left: 20.0,
                      right: 20.0,
                      height: 38.0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (canPop)
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 16,
                                  color: Color(0xFF5F33E1),
                                ),
                              ),
                            )
                          else
                            const SizedBox(width: 38),
                          const Text(
                            'My Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 38),
                        ],
                      ),
                    ),

                    // Shrinking Rounded Avatar Card
                    Positioned(
                      left: avatarLeft,
                      top: avatarTop,
                      child: EntranceMotion(
                        delay: const Duration(milliseconds: 150),
                        initialScale: 0.5,
                        initialRotationTurns: -0.04,
                        scaleCurve: AppMotion.entranceScaleCurve,
                        child: Container(
                          width: avatarSize,
                          height: avatarSize,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(avatarRadius),
                            border: Border.all(
                              color: Colors.white,
                              width: avatarBorder,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 16 * (1.0 - shrinkT * 0.5),
                                offset: Offset(0, 6 * (1.0 - shrinkT * 0.5)),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              displayName[0].toUpperCase(),
                              style: TextStyle(
                                fontSize: avatarFontSize,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF5F33E1),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Name, verified badge, and role label displayed below the Profile header.
class ProfileIdentitySection extends StatelessWidget {
  const ProfileIdentitySection({
    required this.displayName,
    this.role = 'TaskFlow Member',
    super.key,
  });

  final String displayName;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 14),
        // Name & Verified Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EntranceMotion(
              delay: const Duration(milliseconds: 300),
              slideOffset: const Offset(0, 14),
              child: Text(
                displayName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ),
            const SizedBox(width: 6),
            EntranceMotion(
              delay: const Duration(milliseconds: 450),
              duration: const Duration(milliseconds: 550),
              initialScale: 0.0,
              scaleCurve: AppMotion.celebrateCurve,
              child: const Icon(
                Icons.verified_rounded,
                color: Color(0xFF5F33E1),
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // Role / Tag
        EntranceMotion(
          delay: const Duration(milliseconds: 500),
          child: Text(
            role,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF7A5AF8),
            ),
          ),
        ),
      ],
    );
  }
}

/// Non-sliver ProfileHeader retained for compatibility if embedded directly.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.user,
    this.role = 'TaskFlow Member',
    super.key,
  });

  final UserEntity? user;
  final String role;

  static String resolveDisplayName(UserEntity? user) {
    final name = user?.name.trim();
    return name == null || name.isEmpty ? 'User' : name;
  }

  @override
  Widget build(BuildContext context) {
    final displayName = resolveDisplayName(user);
    final canPop = Navigator.of(context).canPop();

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5F33E1), Color(0xFF7A5AF8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (canPop)
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16,
                              color: Color(0xFF5F33E1),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 38),
                      const Text(
                        'My Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 38),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        displayName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5F33E1),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
        ProfileIdentitySection(displayName: displayName, role: role),
      ],
    );
  }
}
