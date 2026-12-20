import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Drifting hearts and sparkles that gently float up the screen.
class FloatingDecor extends StatefulWidget {
  const FloatingDecor({super.key, this.count = 5});

  final int count;

  @override
  State<FloatingDecor> createState() => _FloatingDecorState();
}

class _FloatingDecorState extends State<FloatingDecor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _particles = List.generate(widget.count, (i) => _Particle.random(i));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              return SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    for (final p in _particles) _buildParticle(p, w, h),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildParticle(_Particle p, double w, double h) {
    final progress = (p.speed * _controller.value + p.offset) % 1.0;
    final x = p.startX * w +
        math.sin(progress * math.pi * 2 * p.waves + p.phase) * p.drift;
    final y = h + 20 - progress * (h + 60);
    final opacity = math.sin(progress * math.pi).clamp(0.0, 1.0) * 0.45;
    final scale = 0.75 + 0.45 * math.sin(progress * math.pi);

    return Positioned(
      left: x,
      top: y,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: Icon(p.icon, color: p.color, size: p.size),
        ),
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.icon,
    required this.color,
    required this.startX,
    required this.offset,
    required this.speed,
    required this.size,
    required this.drift,
    required this.waves,
    required this.phase,
  });

  final IconData icon;
  final Color color;
  final double startX;
  final double offset;
  final double speed;
  final double size;
  final double drift;
  final double waves;
  final double phase;

  static const _icons = [Icons.favorite, Icons.auto_awesome];

  static _Particle random(int seed) {
    final r = math.Random(seed * 97 + 7);
    return _Particle(
      icon: _icons[seed % _icons.length],
      color: AppColors.accents[seed % AppColors.accents.length]
          .withValues(alpha: 0.55),
      startX: 0.05 + r.nextDouble() * 0.9,
      offset: r.nextDouble(),
      speed: 0.30 + r.nextDouble() * 0.25,
      size: 12 + r.nextDouble() * 10,
      drift: 10 + r.nextDouble() * 16,
      waves: 1 + r.nextDouble() * 2,
      phase: r.nextDouble() * math.pi * 2,
    );
  }
}
