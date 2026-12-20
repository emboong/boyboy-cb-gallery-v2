import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../common/doodles.dart';

/// Album chapter heading: month, dotted rule and moment count.
class ChapterHeader extends StatelessWidget {
  const ChapterHeader({super.key, required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.fraunces(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(child: DottedLine(color: AppColors.paperLine)),
        const SizedBox(width: 14),
        Text(
          count == 1 ? '1 moment' : '$count moments',
          style: GoogleFonts.caveat(
            fontSize: 18,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }
}
