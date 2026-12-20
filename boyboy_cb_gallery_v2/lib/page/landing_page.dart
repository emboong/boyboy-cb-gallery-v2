import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controller/data_controller.dart';
import '../model/data_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../utils/formats.dart';
import '../widgets/common/doodles.dart';
import '../widgets/common/entrance.dart';
import '../widgets/common/paper_background.dart';
import '../widgets/landing/landing_description.dart';
import '../widgets/landing/landing_title.dart';
import '../widgets/landing/photo_collage.dart';
import '../widgets/landing/welcome_button.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<GalleryController>();
    final items = ctrl.items;
    final width = AppLayout.screenWidth(context);
    final wide = width >= 900;
    final sidePadding = AppLayout.sidePadding(context);
    final collageHeight = wide
        ? (MediaQuery.sizeOf(context).height * 0.66).clamp(420.0, 600.0)
        : ((width - sidePadding * 2) * 0.78).clamp(300.0, 520.0);

    final textColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const FadeSlideIn(child: LandingTitle()),
        const SizedBox(height: 22),
        SizedBox(
          width: wide ? 420 : 520,
          child: const FadeSlideIn(
            delay: Duration(milliseconds: 130),
            child: LandingDescription(),
          ),
        ),
        const SizedBox(height: 34),
        const FadeSlideIn(
          delay: Duration(milliseconds: 260),
          child: WelcomeButton(),
        ),
        const SizedBox(height: 26),
        FadeSlideIn(
          delay: const Duration(milliseconds: 380),
          child: _StatsRow(items: items),
        ),
        const SizedBox(height: 34),
        const FadeSlideIn(
          delay: Duration(milliseconds: 460),
          child: _FooterNote(),
        ),
      ],
    );

    return Scaffold(
      body: PaperBackground(
        animate: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppLayout.contentMaxWidth,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: sidePadding,
                          vertical: wide ? 40 : 28,
                        ),
                        child: wide
                            ? Row(
                                children: [
                                  Expanded(flex: 5, child: textColumn),
                                  const SizedBox(width: 48),
                                  Expanded(
                                    flex: 6,
                                    child: SizedBox(
                                      height: collageHeight,
                                      child: PhotoCollage(items: items),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  textColumn,
                                  const SizedBox(height: 36),
                                  SizedBox(
                                    height: collageHeight,
                                    width: double.infinity,
                                    child: PhotoCollage(items: items),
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

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.items});

  final List<GalleryItem> items;

  @override
  Widget build(BuildContext context) {
    final String label;
    if (items.isEmpty) {
      label = 'our story starts here';
    } else {
      final oldest = items.reduce(
        (a, b) => a.memoryDate.isBefore(b.memoryDate) ? a : b,
      );
      final count = items.length;
      label = '${count == 1 ? '1 moment' : '$count moments'}'
          ' · since ${monthYear(oldest.memoryDate)}';
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 2,
      children: [
        const Icon(Icons.favorite, size: 13, color: AppColors.blushDeep),
        Text(
          label,
          style: GoogleFonts.quicksand(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: AppColors.inkSoft,
          ),
        ),
      ],
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 2,
      children: [
        const HeartDoodle(size: 16, color: AppColors.blushDeep),
        Text(
          'made with love, just for us',
          style: GoogleFonts.caveat(
            fontSize: 18,
            color: AppColors.inkFaint,
          ),
        ),
      ],
    );
  }
}
