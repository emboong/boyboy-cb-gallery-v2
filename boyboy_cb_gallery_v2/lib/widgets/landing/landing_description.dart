import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';

/// Short warm tagline under the landing headline.
class LandingDescription extends StatelessWidget {
  const LandingDescription({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'A tiny corner of the internet for Boyboy & CB — every silly date, '
      'every ordinary Tuesday, kept somewhere safe.',
      style: GoogleFonts.quicksand(
        fontSize: 15.5,
        height: 1.65,
        fontWeight: FontWeight.w500,
        color: AppColors.inkSoft,
      ),
    );
  }
}
