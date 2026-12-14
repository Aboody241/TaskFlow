import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Checkbox with rich text agreement for terms & conditions and privacy policy,
/// supporting elastic pop and submit-blocked shake.
class TermsAgreementCheckbox extends StatefulWidget {
  const TermsAgreementCheckbox({
    required this.value,
    required this.onChanged,
    this.onTermsTap,
    this.onPrivacyTap,
    this.shakeTrigger = 0,
    this.checkboxKey,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;
  final int shakeTrigger;
  final Key? checkboxKey;

  @override
  State<TermsAgreementCheckbox> createState() => _TermsAgreementCheckboxState();
}

class _TermsAgreementCheckboxState extends State<TermsAgreementCheckbox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didUpdateWidget(covariant TermsAgreementCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger > oldWidget.shakeTrigger &&
        !AppMotion.isReduced(context)) {
      HapticFeedback.lightImpact();
      _shakeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final dx = (reduced || t == 0 || t == 1)
            ? 0.0
            : math.sin(t * math.pi * 4) * 6.0 * (1.0 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            key: widget.checkboxKey,
            onTap: () => widget.onChanged(!widget.value),
            child: AnimatedScale(
              scale: widget.value ? 1.0 : 0.96,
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
                  color: widget.value ? const Color(0xFF7A5AF8) : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: widget.value
                        ? const Color(0xFF7A5AF8)
                        : const Color(0xFFD0D5DD),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: widget.value
                    ? const Icon(Icons.check, size: 13, color: Colors.white)
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'I agree with ',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF344054),
                  fontWeight: FontWeight.w400,
                ),
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: widget.onTermsTap,
                      child: const Text(
                        'terms & conditions',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF7A5AF8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: widget.onPrivacyTap,
                      child: const Text(
                        'privacy policy',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF7A5AF8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
