import 'package:flutter/material.dart';

import '../../page/main_page.dart';
import '../../widgets/common/gradient_button.dart';

/// The big "enter" button that leads to the gallery.
class WelcomeButton extends StatelessWidget {
  const WelcomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MainPage()),
        );
      },
      label: 'Lezgow!',
      icon: Icons.auto_awesome,
      height: 56,
    );
  }
}
