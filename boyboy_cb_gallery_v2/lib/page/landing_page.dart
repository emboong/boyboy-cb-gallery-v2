import 'package:boyboy_cb_gallery_v2/theme/app_colors.dart';
import 'package:boyboy_cb_gallery_v2/theme/app_layout.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/cute_background.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/entrance.dart';
import 'package:boyboy_cb_gallery_v2/widgets/landing/landing_description.dart';
import 'package:boyboy_cb_gallery_v2/widgets/landing/landing_title.dart';
import 'package:boyboy_cb_gallery_v2/widgets/landing/welcome_button.dart';
import 'package:flutter/material.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CuteBackground(
        animate: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppLayout.horizontalPadding(context),
                      vertical: 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const FadeSlideIn(child: LandingTitle()),
                            const SizedBox(height: 20),
                            const FadeSlideIn(
                              delay: Duration(milliseconds: 150),
                              child: LandingDescription(),
                            ),
                            const SizedBox(height: 44),
                            const FadeSlideIn(
                              delay: Duration(milliseconds: 300),
                              child: WelcomeButton(),
                            ),
                            const SizedBox(height: 48),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 450),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.favorite,
                                      size: 12, color: AppColors.rose),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Made with love for our little gallery',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.inkSoft
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
