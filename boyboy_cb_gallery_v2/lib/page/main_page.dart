import 'package:boyboy_cb_gallery_v2/controller/data_controller.dart';
import 'package:boyboy_cb_gallery_v2/theme/app_layout.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/cute_background.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/empty_state.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/entrance.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/fab.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/gallery_header.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/photo_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testInitialConnection();
    });
  }

  Future<void> _testInitialConnection() async {
    final ctrl = context.read<GalleryController>();
    try {
      final result = await ctrl.testConnection();
      if (!result['success'] && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection issue: ${result['message']}'),
            backgroundColor: const Color(0xFFE9A23B),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to test connection: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<GalleryController>();
    final items = ctrl.items;

    return Scaffold(
      floatingActionButton: OutlinedFAB(controller: ctrl),
      body: CuteBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: RefreshIndicator(
                onRefresh: () => ctrl.loadItems(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 32, 16, 20),
                        child: FadeSlideIn(
                          child: GalleryHeader(itemCount: items.length),
                        ),
                      ),
                    ),
                    if (ctrl.loading && items.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 80),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                    if (!ctrl.loading && items.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 80),
                          child: EmptyState(),
                        ),
                      ),
                    if (items.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppLayout.horizontalPadding(context),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final columns =
                                  AppLayout.gridColumns(constraints.maxWidth);
                              const gap = 16.0;
                              final cardWidth =
                                  (constraints.maxWidth -
                                          gap * (columns - 1)) /
                                      columns;
                              return Wrap(
                                spacing: gap,
                                runSpacing: gap,
                                children: [
                                  for (final (i, item) in items.indexed)
                                    SizedBox(
                                      width: cardWidth,
                                      child: FadeSlideIn(
                                        delay: Duration(
                                          milliseconds:
                                              (i < 8 ? i : 8) * 70,
                                        ),
                                        child: PhotoCard(
                                          imagePath: item.imageUrl,
                                          message: item.message,
                                          created: item.createdAt,
                                          heroTag: item.id,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
