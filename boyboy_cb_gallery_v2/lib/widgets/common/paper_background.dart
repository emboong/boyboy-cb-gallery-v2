import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'floating_decor.dart';

/// Warm paper background: dot grid, soft sunlit glows and optional
/// drifting doodles.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, this.child, this.animate = false});

  final Widget? child;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.paper),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _PaperPainter()),
          ),
          if (animate) const Positioned.fill(child: FloatingDecor()),
          if (child != null) Positioned.fill(child: child!),
        ],
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Sunlit glows in the corners.
    final blushCenter = Offset(size.width * 0.88, size.height * 0.06);
    final blushGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.blush.withValues(alpha: 0.22),
          AppColors.blush.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: blushCenter, radius: 280));
    canvas.drawCircle(blushCenter, 280, blushGlow);

    final butterCenter = Offset(size.width * 0.05, size.height * 0.92);
    final butterGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.butter.withValues(alpha: 0.30),
          AppColors.butter.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: butterCenter, radius: 320));
    canvas.drawCircle(butterCenter, 320, butterGlow);

    // Paper dot grid.
    final dot = Paint()..color = AppColors.ink.withValues(alpha: 0.05);
    const step = 24.0;
    for (double x = step / 2; x < size.width; x += step) {
      for (double y = step / 2; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.1, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
