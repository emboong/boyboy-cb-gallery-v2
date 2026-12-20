import 'package:flutter/material.dart';

import '../../page/main_page.dart';
import '../common/pill_button.dart';

/// The big "enter" button that leads to the scrapbook.
class WelcomeButton extends StatelessWidget {
  const WelcomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return PillButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MainPage()),
        );
      },
      label: 'open the scrapbook',
      trailingIcon: Icons.arrow_forward_rounded,
      height: 56,
    );
  }
}
