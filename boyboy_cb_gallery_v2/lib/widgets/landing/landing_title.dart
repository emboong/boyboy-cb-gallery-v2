import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../common/doodles.dart';
import '../common/tape_strip.dart';

/// Landing headline: eyebrow tag, soft-serif headline and a doodle underline.
class LandingTitle extends StatelessWidget {
  const LandingTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final width = AppLayout.screenWidth(context);
    final size = width < 600
        ? 42.0
        : width < 1024
            ? 56.0
            : 64.0;
    final display = GoogleFonts.fraunces(
      fontSize: size,
      height: 1.06,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 9,
          runSpacing: 4,
          children: [
            const TapeStrip(
              color: AppColors.butter,
              width: 30,
              height: 13,
              angle: -4,
            ),
            Text(
              'our little archive · est. 2025',
              style: GoogleFonts.quicksand(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: AppColors.inkSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('the little things,', style: display),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text('kept forever.', style: display),
            Positioned(
              left: 2,
              right: size * 0.8,
              bottom: -4,
              child: UnderlineDoodle(
                width: size * 2.2,
                color: AppColors.blushDeep.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
