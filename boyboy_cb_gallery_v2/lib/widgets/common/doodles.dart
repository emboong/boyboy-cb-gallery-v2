import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Hand-drawn heart outline.
class HeartDoodle extends StatelessWidget {
  const HeartDoodle({
    super.key,
    this.size = 48,
    this.color = AppColors.blushDeep,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _HeartPainter(color: color, strokeWidth: size * 0.07),
    );
  }
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, h * 0.92)
      ..cubicTo(w * 0.08, h * 0.58, w * 0.02, h * 0.24, w * 0.26, h * 0.14)
      ..cubicTo(w * 0.42, h * 0.07, w * 0.5, h * 0.20, w * 0.5, h * 0.32)
      ..cubicTo(w * 0.5, h * 0.20, w * 0.58, h * 0.07, w * 0.74, h * 0.14)
      ..cubicTo(w * 0.98, h * 0.24, w * 0.92, h * 0.58, w * 0.5, h * 0.92);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeartPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Hand-drawn four-point sparkle.
class SparkleDoodle extends StatelessWidget {
  const SparkleDoodle({
    super.key,
    this.size = 32,
    this.color = AppColors.blushDeep,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color: color, strokeWidth: size * 0.08),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final path = Path()
      ..moveTo(cx, h * 0.06)
      ..quadraticBezierTo(cx + w * 0.08, cy - h * 0.08, w * 0.94, cy)
      ..quadraticBezierTo(cx + w * 0.08, cy + h * 0.08, cx, h * 0.94)
      ..quadraticBezierTo(cx - w * 0.08, cy + h * 0.08, w * 0.06, cy)
      ..quadraticBezierTo(cx - w * 0.08, cy - h * 0.08, cx, h * 0.06)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Wobbly hand-drawn underline.
class UnderlineDoodle extends StatelessWidget {
  const UnderlineDoodle({
    super.key,
    this.width = 180,
    this.color = AppColors.blushDeep,
  });

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, 10),
      painter: _UnderlinePainter(color: color),
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(2, h * 0.55)
      ..cubicTo(w * 0.22, h * 0.15, w * 0.38, h * 0.9, w * 0.55, h * 0.5)
      ..cubicTo(w * 0.7, h * 0.18, w * 0.84, h * 0.75, w - 2, h * 0.35);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _UnderlinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Dotted rule used between album chapters.
class DottedLine extends StatelessWidget {
  const DottedLine({super.key, this.color = AppColors.paperLine});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: CustomPaint(painter: _DottedLinePainter(color: color)),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const gap = 9.0;
    for (double x = 2; x < size.width; x += gap) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
