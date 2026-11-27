import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({super.key});

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bellController;
  Timer? _bellTimer;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _bellController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    if (AppMotion.isReduced(context)) {
      _bellController.value = 1.0;
      return;
    }

    _bellTimer = Timer(const Duration(milliseconds: 360), () {
      if (mounted) {
        _bellController.forward();
      }
    });
  }

  @override
  void dispose() {
    _bellTimer?.cancel();
    _bellController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final userName = authState is Authenticated
            ? authState.user.name
            : 'Livia Vaccaro';

        return Row(
          children: [
            // User Avatar (0ms, scale 0 -> 1, easeOutBack)
            EntranceMotion(
              delay: Duration.zero,
              fade: false,
              initialScale: 0.0,
              scaleCurve: AppMotion.entranceScaleCurve,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5F33E1), Color(0xFF8F67F8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Greeting & Name (80ms, then +60ms apart: fade + 16px horizontal slide)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  EntranceMotion(
                    delay: const Duration(milliseconds: 80),
                    slideOffset: const Offset(-AppMotion.horizontalSlidePx, 0),
                    child: Text(
                      'Hello!',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  EntranceMotion(
                    delay: const Duration(milliseconds: 140),
                    slideOffset: const Offset(-AppMotion.horizontalSlidePx, 0),
                    child: Text(
                      userName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryOf(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Notification Bell with Badge (160ms fade in, then double shake & dot pop)
            EntranceMotion(
              delay: const Duration(milliseconds: 160),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: AnimatedBuilder(
                  animation: _bellController,
                  builder: (context, _) {
                    final t = _bellController.value;
                    final shakeAngle = reduced || t == 0 || t == 1
                        ? 0.0
                        : math.sin(t * math.pi * 4) * 0.22 * (1.0 - t * 0.35);
                    final dotScale = reduced
                        ? 1.0
                        : const Interval(
                            0.35,
                            1.0,
                            curve: AppMotion.entranceScaleCurve,
                          ).transform(t);

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.rotate(
                          angle: shakeAngle,
                          child: Icon(
                            Icons.notifications_none_rounded,
                            size: 24,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 11,
                          child: Transform.scale(
                            scale: dotScale,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
