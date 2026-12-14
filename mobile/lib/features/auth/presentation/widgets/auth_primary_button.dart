import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';

/// Primary action pill-shaped button with brand purple gradient, pill-shaped
/// shadow (unclipped), and loading/success morphing.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isSuccess = false,
    this.buttonKey,
    this.gradient,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;
  final Key? buttonKey;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final isBusy = isLoading || isSuccess;
    final maxTargetWidth = MediaQuery.sizeOf(context).width;

    return Center(
      child: TapScale(
        enabled: !isBusy,
        child: AnimatedContainer(
          duration: AppMotion.durationOf(context, AppMotion.medium),
          curve: Curves.easeInOutCubic,
          width: isBusy ? 52.0 : maxTargetWidth,
          height: 52.0,
          decoration: BoxDecoration(
            gradient:
                gradient ??
                const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF8A63F8), Color(0xFF673BE1)],
                ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7A5AF8).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            key: buttonKey,
            onPressed: isBusy ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              padding: EdgeInsets.zero,
              shape: const StadiumBorder(),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.durationOf(context, AppMotion.fast),
                child: isSuccess
                    ? const Icon(
                        Icons.check_rounded,
                        key: ValueKey<String>('success_check'),
                        color: Colors.white,
                        size: 24,
                      )
                    : isLoading
                    ? const SizedBox(
                        key: ValueKey<String>('loading_spinner'),
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        label,
                        key: ValueKey<String>('label_$label'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
