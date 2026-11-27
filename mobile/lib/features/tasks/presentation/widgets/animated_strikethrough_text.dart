import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Displays text with an animated strikethrough stroke that draws across
/// single-line or multi-line titles and respects LTR / RTL directionality.
class AnimatedStrikethroughText extends StatelessWidget {
  const AnimatedStrikethroughText({
    required this.text,
    required this.style,
    required this.progress,
    this.dimmedColor,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String text;
  final TextStyle style;
  final double progress;
  final Color? dimmedColor;
  final int? maxLines;
  final TextOverflow? overflow;

  static bool _hasRtlCharacters(String value) {
    for (final code in value.runes) {
      if ((code >= 0x0590 && code <= 0x08FF) ||
          (code >= 0xFB1D && code <= 0xFDFF) ||
          (code >= 0xFE70 && code <= 0xFEFF)) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = Color.lerp(
      style.color,
      dimmedColor ?? Colors.grey.shade400,
      progress.clamp(0.0, 1.0),
    );
    final effectiveStyle = style.copyWith(
      color: effectiveColor,
      decoration: TextDecoration.none,
    );
    final inheritedDir = Directionality.of(context);
    final textDirection = _hasRtlCharacters(text)
        ? TextDirection.rtl
        : inheritedDir;

    return CustomPaint(
      foregroundPainter: progress > 0
          ? _StrikethroughPainter(
              text: text,
              style: effectiveStyle,
              progress: progress.clamp(0.0, 1.0),
              color: effectiveColor ?? Colors.grey.shade400,
              textDirection: textDirection,
              maxLines: maxLines,
            )
          : null,
      child: Text(
        text,
        style: effectiveStyle,
        maxLines: maxLines,
        overflow: overflow,
        textDirection: textDirection,
      ),
    );
  }
}

class _StrikethroughPainter extends CustomPainter {
  const _StrikethroughPainter({
    required this.text,
    required this.style,
    required this.progress,
    required this.color,
    required this.textDirection,
    this.maxLines,
  });

  final String text;
  final TextStyle style;
  final double progress;
  final Color color;
  final TextDirection textDirection;
  final int? maxLines;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || text.isEmpty) return;

    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      maxLines: maxLines,
      ellipsis: maxLines != null ? '…' : null,
    )..layout(maxWidth: size.width);

    final lines = tp.computeLineMetrics();
    if (lines.isEmpty) return;

    final totalWidth = lines.fold<double>(0.0, (sum, line) => sum + line.width);
    if (totalWidth <= 0) return;

    var remaining = totalWidth * progress;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final isRtl = textDirection == TextDirection.rtl;

    for (final line in lines) {
      if (remaining <= 0) break;
      final drawWidth = math.min(remaining, line.width);
      final y = line.baseline - line.ascent * 0.32;
      final startX = isRtl ? line.left + line.width : line.left;
      final endX = isRtl ? startX - drawWidth : startX + drawWidth;

      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
      remaining -= drawWidth;
    }
  }

  @override
  bool shouldRepaint(covariant _StrikethroughPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.style != style ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.maxLines != maxLines;
  }
}
