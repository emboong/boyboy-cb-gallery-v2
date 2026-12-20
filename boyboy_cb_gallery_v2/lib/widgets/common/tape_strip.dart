import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A little strip of washi tape used to "stick" photos onto the page.
class TapeStrip extends StatelessWidget {
  const TapeStrip({
    super.key,
    required this.color,
    this.width = 64,
    this.height = 20,
    this.angle = -5,
  });

  final Color color;
  final double width;
  final double height;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 0.5,
          ),
        ),
      ),
    );
  }
}
