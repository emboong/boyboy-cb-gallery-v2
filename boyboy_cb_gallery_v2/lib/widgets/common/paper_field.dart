import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Soft paper-colored input container.
class PaperField extends StatelessWidget {
  const PaperField({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paperDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.paperLine),
      ),
      child: child,
    );
  }
}
