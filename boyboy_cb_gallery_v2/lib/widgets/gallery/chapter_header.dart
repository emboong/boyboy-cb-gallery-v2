import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../common/doodles.dart';

/// Album chapter heading: month, dotted rule and moment count.
/// Stacks into two rows on very narrow screens or with large text.
class ChapterHeader extends StatelessWidget {
  const ChapterHeader({super.key, required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.fraunces(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    );
    final countText = Text(
      count == 1 ? '1 moment' : '$count moments',
      style: GoogleFonts.caveat(
        fontSize: 18,
        color: AppColors.inkSoft,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaledFont = MediaQuery.textScalerOf(context).scale(16);
        final stacked = constraints.maxWidth < 320 || scaledFont > 18;

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleText,
              const SizedBox(height: 4),
              Row(
                children: [
                  const Expanded(
                    child: DottedLine(color: AppColors.paperLine),
                  ),
                  const SizedBox(width: 10),
                  countText,
                ],
              ),
            ],
          );
        }

        return Row(
          children: [
            titleText,
            const SizedBox(width: 14),
            const Expanded(child: DottedLine(color: AppColors.paperLine)),
            const SizedBox(width: 14),
            countText,
          ],
        );
      },
    );
  }
}
