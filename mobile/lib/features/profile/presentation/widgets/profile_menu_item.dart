import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';

class ProfileMenuItem extends StatefulWidget {
  const ProfileMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leadingIcon,
    this.iconOffsetX = 0.0,
    this.iconColor = AppColors.primary,
    this.iconBgColor = const Color(0xFFECE7FE),
    this.isDestructive = false,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leadingIcon;
  final double iconOffsetX;
  final Color iconColor;
  final Color iconBgColor;
  final bool isDestructive;
  final VoidCallback? onTap;

  @override
  State<ProfileMenuItem> createState() => _ProfileMenuItemState();
}

class _ProfileMenuItemState extends State<ProfileMenuItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final titleColor = widget.isDestructive
        ? const Color(0xFFEF4444)
        : AppColors.textPrimaryOf(context);
    final reduced = AppMotion.isReduced(context);
    final chevronOffset = (_isPressed && !reduced) ? 4.0 : 0.0;
    final highlightColor = (_isPressed && widget.onTap != null && !reduced)
        ? (widget.isDestructive
              ? const Color(0xFFEF4444).withValues(alpha: 0.07)
              : AppColors.primary.withValues(alpha: 0.06))
        : Colors.transparent;

    return AnimatedContainer(
      duration: AppMotion.durationOf(context, AppMotion.fast),
      curve: AppMotion.opacityCurve,
      decoration: BoxDecoration(
        color: highlightColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: widget.onTap,
        onTapDown: widget.onTap != null
            ? (_) => setState(() => _isPressed = true)
            : null,
        onTapUp: widget.onTap != null
            ? (_) => setState(() => _isPressed = false)
            : null,
        onTapCancel: widget.onTap != null
            ? () => setState(() => _isPressed = false)
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: widget.isDestructive
                      ? const Color(0xFFFEE2E2)
                      : widget.iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AnimatedContainer(
                  duration: AppMotion.durationOf(context, AppMotion.fast),
                  curve: AppMotion.entranceSlideCurve,
                  transform: Matrix4.translationValues(
                    reduced ? 0.0 : widget.iconOffsetX,
                    0.0,
                    0.0,
                  ),
                  child:
                      widget.leadingIcon ??
                      Icon(
                        widget.icon,
                        color: widget.isDestructive
                            ? const Color(0xFFEF4444)
                            : widget.iconColor,
                        size: 20,
                      ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              widget.trailing ??
                  AnimatedContainer(
                    duration: AppMotion.durationOf(context, AppMotion.fast),
                    curve: AppMotion.entranceSlideCurve,
                    transform: Matrix4.translationValues(
                      chevronOffset,
                      0.0,
                      0.0,
                    ),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.grey.shade400,
                      size: 22,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
