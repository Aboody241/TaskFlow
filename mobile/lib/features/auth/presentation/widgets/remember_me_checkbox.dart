import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Custom styled rounded purple checkbox with "Remember Me" label and elastic pop.
class RememberMeCheckbox extends StatelessWidget {
  const RememberMeCheckbox({
    required this.value,
    required this.onChanged,
    this.checkboxKey,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Key? checkboxKey;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);

    return GestureDetector(
      key: checkboxKey,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: value ? 1.0 : 0.96,
            duration: AppMotion.durationOf(
              context,
              const Duration(milliseconds: 320),
            ),
            curve: AppMotion.celebrateCurve,
            child: AnimatedContainer(
              duration: AppMotion.durationOf(context, AppMotion.fast),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: value ? const Color(0xFF7A5AF8) : Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: value
                      ? const Color(0xFF7A5AF8)
                      : const Color(0xFFD0D5DD),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: value
                  ? AnimatedScale(
                      scale: 1.0,
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      curve: AppMotion.celebrateCurve,
                      child: const Icon(
                        Icons.check,
                        size: 13,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Remember Me',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF344054),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
