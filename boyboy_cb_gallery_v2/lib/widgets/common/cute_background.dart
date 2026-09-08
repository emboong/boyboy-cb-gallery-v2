import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'floating_decor.dart';

/// Full-page pastel gradient background with painted sparkles/hearts
/// and optional drifting decorations.
class CuteBackground extends StatelessWidget {
  const CuteBackground({super.key, this.child, this.animate = false});

  final Widget? child;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.background),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _CuteBackdropPainter()),
          ),
          if (animate) const Positioned.fill(child: FloatingDecor()),
          if (child != null) Positioned.fill(child: child!),
        ],
      ),
    );
  }
}

class _CuteBackdropPainter extends CustomPainter {
  const _CuteBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final blob = Paint()..color = Colors.white.withValues(alpha: 0.16);
    canvas.drawCircle(Offset(w * 0.88, h * 0.10), w * 0.24, blob);
    canvas.drawCircle(Offset(w * 0.06, h * 0.86), w * 0.28, blob);
    canvas.drawCircle(Offset(w * 0.60, h * 1.06), w * 0.32, blob);

    const sparkles = <(IconData, double, double, double)>[
      (Icons.auto_awesome, 0.10, 0.16, 20),
      (Icons.auto_awesome, 0.30, 0.07, 14),
      (Icons.auto_awesome, 0.50, 0.34, 12),
      (Icons.auto_awesome, 0.88, 0.42, 16),
      (Icons.favorite, 0.82, 0.22, 16),
      (Icons.favorite, 0.68, 0.60, 14),
      (Icons.favorite, 0.92, 0.78, 18),
      (Icons.favorite, 0.40, 0.94, 16),
    ];

    for (final (icon, fx, fy, size) in sparkles) {
      final painter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontSize: size,
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            color: Colors.white.withValues(alpha: 0.45),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(w * fx, h * fy));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
