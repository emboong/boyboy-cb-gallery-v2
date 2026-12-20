import 'package:boyboy_cb_gallery_v2/controller/data_controller.dart';
import 'package:boyboy_cb_gallery_v2/model/data_model.dart';
import 'package:boyboy_cb_gallery_v2/theme/app_colors.dart';
import 'package:boyboy_cb_gallery_v2/theme/app_layout.dart';
import 'package:boyboy_cb_gallery_v2/utils/formats.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/doodles.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/entrance.dart';
import 'package:boyboy_cb_gallery_v2/widgets/common/paper_background.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/chapter_header.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/empty_scrapbook.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/fab.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/featured_memory.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/gallery_top_bar.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/image_viewer_page.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/polaroid_card.dart';
import 'package:boyboy_cb_gallery_v2/widgets/gallery/skeleton_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _newestFirst = true;
  bool _searchOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testInitialConnection();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  List<GalleryItem> _visibleItems(List<GalleryItem> items) {
    final query = _query.toLowerCase();
    final filtered = query.isEmpty
        ? List<GalleryItem>.from(items)
        : items
            .where((item) => item.message.toLowerCase().contains(query))
            .toList();
    filtered.sort((a, b) {
      final byDate = _newestFirst
          ? b.memoryDate.compareTo(a.memoryDate)
          : a.memoryDate.compareTo(b.memoryDate);
      if (byDate != 0) return byDate;
      return _newestFirst
          ? b.addedAt.compareTo(a.addedAt)
          : a.addedAt.compareTo(b.addedAt);
    });
    return filtered;
  }

  List<_Chapter> _chapters(List<GalleryItem> items) {
    final chapters = <_Chapter>[];
    for (final item in items) {
      final label = monthYear(item.memoryDate);
      if (chapters.isEmpty || chapters.last.label != label) {
        chapters.add(_Chapter(label));
      }
      chapters.last.items.add(item);
    }
    return chapters;
  }

  double _imageHeight(int index, int columns) {
    const wideHeights = [252.0, 300.0, 232.0, 286.0, 318.0, 244.0];
    const narrowHeights = [260.0, 300.0, 240.0];
    final heights = columns == 1 ? narrowHeights : wideHeights;
    return heights[index % heights.length];
  }

  void _openViewer(
    BuildContext context,
    GalleryController controller,
    List<GalleryItem> items,
    int index,
  ) {
    if (index < 0 || items.isEmpty) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ImageViewerPage(
          items: items,
          initialIndex: index,
          controller: controller,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<GalleryController>();
    final width = AppLayout.screenWidth(context);
    final columns = AppLayout.gridColumns(width);
    final pad = AppLayout.sidePadding(context);
    final compact = AppLayout.usesFloatingAdd(context);

    final visible = _visibleItems(ctrl.items);
    final showFeatured =
        _query.isEmpty && _newestFirst && visible.isNotEmpty;
    final featured = showFeatured ? visible.first : null;
    final gridItems = showFeatured ? visible.sublist(1) : visible;
    final chapters = _chapters(gridItems);

    return Scaffold(
      backgroundColor: AppColors.paper,
      floatingActionButton: compact ? OutlinedFAB(controller: ctrl) : null,
      body: PaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              GalleryTopBar(
                searchController: _searchCtrl,
                onSearchChanged: (value) =>
                    setState(() => _query = value.trim()),
                newestFirst: _newestFirst,
                onToggleSort: () =>
                    setState(() => _newestFirst = !_newestFirst),
                onAdd: () => showAddMemorySheet(context, ctrl),
                searchOpen: _searchOpen,
                onToggleSearch: () =>
                    setState(() => _searchOpen = !_searchOpen),
                onClearSearch: _clearSearch,
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ctrl.loadItems(),
                  color: AppColors.ink,
                  backgroundColor: AppColors.paper,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(pad, 30, pad, 20),
                        sliver: SliverToBoxAdapter(
                          child: _PageIntro(
                            query: _query,
                            resultCount: visible.length,
                          ),
                        ),
                      ),
                      if (ctrl.loading && ctrl.items.isEmpty)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
                          sliver: SliverMasonryGrid.count(
                            crossAxisCount: columns,
                            mainAxisSpacing: 26,
                            crossAxisSpacing: 24,
                            childCount: 3,
                            itemBuilder: (context, index) => SkeletonCard(
                              imageHeight: _imageHeight(index, columns),
                            ),
                          ),
                        )
                      else if (ctrl.items.isEmpty)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(pad, 10, pad, 40),
                          sliver: SliverToBoxAdapter(
                            child: EmptyScrapbook(
                              onAdd: () => showAddMemorySheet(context, ctrl),
                            ),
                          ),
                        )
                      else if (visible.isEmpty)
                        SliverToBoxAdapter(
                          child: _NoResults(
                            query: _query,
                            onClear: _clearSearch,
                          ),
                        )
                      else ...[
                        if (featured != null)
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 0, pad, 30),
                            sliver: SliverToBoxAdapter(
                              child: FadeSlideIn(
                                child: FeaturedMemory(
                                  item: featured,
                                  onTap: () =>
                                      _openViewer(context, ctrl, visible, 0),
                                ),
                              ),
                            ),
                          ),
                        for (final chapter in chapters) ...[
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 6, pad, 14),
                            sliver: SliverToBoxAdapter(
                              child: ChapterHeader(
                                title: chapter.label,
                                count: chapter.items.length,
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(pad, 0, pad, 26),
                            sliver: SliverMasonryGrid.count(
                              crossAxisCount: columns,
                              mainAxisSpacing: 26,
                              crossAxisSpacing: 24,
                              childCount: chapter.items.length,
                              itemBuilder: (context, index) {
                                final item = chapter.items[index];
                                return FadeSlideIn(
                                  delay: Duration(
                                    milliseconds:
                                        (index < 8 ? index : 8) * 60,
                                  ),
                                  child: PolaroidCard(
                                    imagePath: item.imageUrl,
                                    message: item.message,
                                    memoryDate: item.memoryDate,
                                    heroTag: item.id,
                                    tapeColor: AppColors.tapeColors[
                                        index % AppColors.tapeColors.length],
                                    tilt: index.isEven ? -1.3 : 1.1,
                                    imageHeight:
                                        _imageHeight(index, columns),
                                    onTap: () => _openViewer(
                                      context,
                                      ctrl,
                                      visible,
                                      visible.indexOf(item),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 120),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageIntro extends StatelessWidget {
  const _PageIntro({required this.query, required this.resultCount});

  final String query;
  final int resultCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          query.isEmpty ? 'our little moments' : 'search results',
          style: GoogleFonts.fraunces(
            fontSize: 34,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          query.isEmpty
              ? '“Pictures freeze moments in time, but memories last forever.”'
              : '$resultCount ${resultCount == 1 ? 'moment' : 'moments'} found for “$query”',
          style: query.isEmpty
              ? GoogleFonts.caveat(
                  fontSize: 20,
                  color: AppColors.inkSoft,
                )
              : GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blushDeep,
                ),
        ),
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SparkleDoodle(size: 40, color: AppColors.blushDeep),
            const SizedBox(height: 16),
            Text(
              'no moments match “$query”',
              textAlign: TextAlign.center,
              style: GoogleFonts.fraunces(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'try another word or clear the search',
              style: GoogleFonts.caveat(
                fontSize: 19,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onClear,
              child: const Text('clear search'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chapter {
  _Chapter(this.label);

  final String label;
  final List<GalleryItem> items = [];
}
