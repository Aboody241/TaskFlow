import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Standardized styled input field for authentication screens.
/// Supports top label, hint, SVG or Icon prefix, and visibility toggle.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    this.label,
    this.hintText,
    this.labelText,
    this.prefixSvgAsset,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.suffixIcon,
    this.obscureText = false,
    this.onToggleObscure,
    this.obscureSvgAsset,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.errorText,
    this.onFieldSubmitted,
    this.inputKey,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hintText;
  final String? labelText;
  final String? prefixSvgAsset;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final Widget? suffixIcon;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final String? obscureSvgAsset;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final ValueChanged<String>? onFieldSubmitted;
  final Key? inputKey;

  @override
  Widget build(BuildContext context) {
    Widget? prefix;
    if (prefixSvgAsset != null) {
      prefix = Padding(
        padding: const EdgeInsets.all(14),
        child: SvgPicture.asset(
          prefixSvgAsset!,
          width: 20,
          height: 20,
        ),
      );
    } else if (prefixIcon != null) {
      prefix = prefixIcon;
    }

    Widget? suffix;
    if (onToggleObscure != null) {
      suffix = IconButton(
        icon: obscureText
            ? (obscureSvgAsset != null
                ? SvgPicture.asset(
                    obscureSvgAsset!,
                    width: 20,
                    height: 20,
                  )
                : const Icon(
                    Icons.visibility_off,
                    color: Color(0xFF7A5AF8),
                    size: 20,
                  ))
            : const Icon(
                Icons.visibility_outlined,
                color: Color(0xFF7A5AF8),
                size: 20,
              ),
        onPressed: onToggleObscure,
      );
    } else if (suffixIcon != null) {
      suffix = suffixIcon;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF344054),
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextFormField(
          key: inputKey,
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF101828),
          ),
          decoration: InputDecoration(
            hintText: hintText,
            labelText: labelText,
            hintStyle: const TextStyle(
              color: Color(0xFF98A2B3),
              fontSize: 14,
            ),
            prefixIcon: prefix,
            prefixIconConstraints: prefixIconConstraints,
            suffixIcon: suffix,
            errorText: errorText,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFD0D5DD),
                width: 1.2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFD0D5DD),
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF7A5AF8),
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.5,
              ),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}

