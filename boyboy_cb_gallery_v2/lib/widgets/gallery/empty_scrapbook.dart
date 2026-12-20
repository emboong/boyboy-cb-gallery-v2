import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../common/dashed_box.dart';
import '../common/doodles.dart';
import '../common/pill_button.dart';

/// Sweet empty state shown when the scrapbook has no pages yet.
class EmptyScrapbook extends StatelessWidget {
  const EmptyScrapbook({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: DashedBox(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HeartDoodle(size: 54, color: AppColors.blushDeep),
              const SizedBox(height: 18),
              Text(
                'our first page is waiting',
                textAlign: TextAlign.center,
                style: GoogleFonts.fraunces(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'add a photo and the little story that goes with it.',
                textAlign: TextAlign.center,
                style: GoogleFonts.caveat(
                  fontSize: 20,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 24),
              PillButton(
                onPressed: onAdd,
                label: 'add our first memory',
                icon: Icons.favorite,
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
