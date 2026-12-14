import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Standardized styled input field for authentication screens.
/// Supports focus glow + prefix icon bounce, animated password visibility
/// toggle, and submit-only validation shake.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    required this.controller,
    this.label,
    this.hintText,
    this.labelText,
    this.prefixSvgAsset,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.suffixIcon,
    this.extraSuffixIcon,
    this.obscureText = false,
    this.onToggleObscure,
    this.obscureSvgAsset,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.errorText,
    this.onFieldSubmitted,
    this.onChanged,
    this.shakeTrigger = 0,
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
  final Widget? extraSuffixIcon;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final String? obscureSvgAsset;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final String? errorText;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final int shakeTrigger;
  final Key? inputKey;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField>
    with TickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  late final AnimationController _iconBounceController;
  late final AnimationController _shakeController;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    _iconBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didUpdateWidget(covariant AuthTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger > oldWidget.shakeTrigger &&
        !AppMotion.isReduced(context)) {
      HapticFeedback.lightImpact();
      _shakeController.forward(from: 0);
    }
  }

  void _onFocusChanged() {
    final focused = _focusNode.hasFocus;
    if (focused == _isFocused) return;
    setState(() => _isFocused = focused);
    if (focused && !AppMotion.isReduced(context)) {
      _iconBounceController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _iconBounceController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);

    Widget? prefix;
    if (widget.prefixSvgAsset != null) {
      prefix = Padding(
        padding: const EdgeInsets.all(14),
        child: SvgPicture.asset(widget.prefixSvgAsset!, width: 20, height: 20),
      );
    } else if (widget.prefixIcon != null) {
      prefix = widget.prefixIcon;
    }

    if (prefix != null) {
      prefix = AnimatedBuilder(
        animation: _iconBounceController,
        builder: (context, child) {
          final t = _iconBounceController.value;
          final scale = (reduced || t == 0 || t == 1)
              ? 1.0
              : 1.0 + 0.15 * math.sin(t * math.pi);
          return Transform.scale(scale: scale, child: child);
        },
        child: prefix,
      );
    }

    Widget? suffix;
    if (widget.onToggleObscure != null) {
      final toggleButton = IconButton(
        icon: AnimatedSwitcher(
          duration: AppMotion.durationOf(context, AppMotion.fast),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: widget.obscureText
              ? (widget.obscureSvgAsset != null
                    ? SvgPicture.asset(
                        widget.obscureSvgAsset!,
                        key: const ValueKey<String>('obscured_svg'),
                        width: 20,
                        height: 20,
                      )
                    : const Icon(
                        Icons.visibility_off,
                        key: ValueKey<String>('obscured_icon'),
                        color: Color(0xFF7A5AF8),
                        size: 20,
                      ))
              : const Icon(
                  Icons.visibility_outlined,
                  key: ValueKey<String>('visible_icon'),
                  color: Color(0xFF7A5AF8),
                  size: 20,
                ),
        ),
        onPressed: widget.onToggleObscure,
      );

      if (widget.extraSuffixIcon != null) {
        suffix = Row(
          mainAxisSize: MainAxisSize.min,
          children: [widget.extraSuffixIcon!, toggleButton],
        );
      } else {
        suffix = toggleButton;
      }
    } else if (widget.suffixIcon != null) {
      suffix = widget.suffixIcon;
    }

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final t = _shakeController.value;
        final dx = (reduced || t == 0 || t == 1)
            ? 0.0
            : math.sin(t * math.pi * 4) * 6.0 * (1.0 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF344054),
              ),
            ),
            const SizedBox(height: 6),
          ],
          AnimatedContainer(
            duration: AppMotion.durationOf(context, AppMotion.fast),
            curve: AppMotion.opacityCurve,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: (_isFocused && widget.errorText == null)
                  ? [
                      BoxShadow(
                        color: const Color(0xFF7A5AF8).withValues(alpha: 0.16),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [],
            ),
            child: TextFormField(
              key: widget.inputKey,
              controller: widget.controller,
              focusNode: _focusNode,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onFieldSubmitted: widget.onFieldSubmitted,
              onChanged: widget.onChanged,
              scrollPadding: const EdgeInsets.only(bottom: 88),
              style: const TextStyle(fontSize: 15, color: Color(0xFF101828)),
              decoration: InputDecoration(
                hintText: widget.hintText,
                labelText: widget.labelText,
                hintStyle: const TextStyle(
                  color: Color(0xFF98A2B3),
                  fontSize: 14,
                ),
                prefixIcon: prefix,
                prefixIconConstraints: widget.prefixIconConstraints,
                suffixIcon: suffix,
                errorText: widget.errorText,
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
                  borderSide: const BorderSide(color: Colors.red, width: 1.2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red, width: 1.5),
                ),
              ),
              validator: widget.validator,
            ),
          ),
        ],
      ),
    );
  }
}
