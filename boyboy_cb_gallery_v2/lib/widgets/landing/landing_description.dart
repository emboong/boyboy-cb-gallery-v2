import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Short cute tagline under the landing title.
class LandingDescription extends StatelessWidget {
  const LandingDescription({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Post your magical and most memorable photos together!',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontSize: 16,
        color: AppColors.inkSoft,
      ),
    );
  }
}
