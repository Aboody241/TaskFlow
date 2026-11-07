import 'package:flutter/material.dart';

/// Checkbox with rich text agreement for terms & conditions and privacy policy.
class TermsAgreementCheckbox extends StatelessWidget {
  const TermsAgreementCheckbox({
    required this.value,
    required this.onChanged,
    this.onTermsTap,
    this.onPrivacyTap,
    this.checkboxKey,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;
  final Key? checkboxKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          key: checkboxKey,
          onTap: () => onChanged(!value),
          child: Container(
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
                ? const Icon(
                    Icons.check,
                    size: 13,
                    color: Colors.white,
                  )
                : null,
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
                    onTap: onTermsTap,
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
                    onTap: onPrivacyTap,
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
    );
  }
}

