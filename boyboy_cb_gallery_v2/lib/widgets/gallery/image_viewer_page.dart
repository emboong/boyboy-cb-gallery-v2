import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controller/data_controller.dart';
import '../../model/data_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/formats.dart';
import 'fab.dart';

/// Swipeable full-screen memory viewer with keyboard navigation and editing.
class ImageViewerPage extends StatefulWidget {
  const ImageViewerPage({
    super.key,
    required this.items,
    required this.controller,
    this.initialIndex = 0,
  });

  final List<GalleryItem> items;
  final GalleryController controller;
  final int initialIndex;

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  late final PageController _controller;
  late final List<GalleryItem> _items;
  late int _index;

  @override
  void initState() {
    super.initState();
    _items = List<GalleryItem>.of(widget.items);
    final last = _items.isEmpty ? 0 : _items.length - 1;
    _index = widget.initialIndex.clamp(0, last);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _items.length) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _editCurrent() async {
    final item = _items[_index];
    final saved = await showAddMemorySheet(
      context,
      widget.controller,
      existing: item,
    );
    if (saved != true || !mounted) return;

    final matches =
        widget.controller.items.where((e) => e.id == item.id).toList();
    if (matches.isEmpty) return;
    setState(() => _items[_index] = matches.first);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        _goTo(_index + 1);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        _goTo(_index - 1);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.of(context).maybePop();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    if (_items.isEmpty) {
      return const Scaffold(backgroundColor: Color(0xFF241820));
    }

    final item = _items[_index];

    return Scaffold(
      backgroundColor: const Color(0xFF241820),
      body: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.1),
              radius: 1.2,
              colors: [Color(0xFF3A2731), Color(0xFF241820)],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _controller,
                onPageChanged: (index) => setState(() => _index = index),
                itemCount: _items.length,
                itemBuilder: (context, index) =>
                    _ViewerImage(item: _items[index]),
              ),
              if (_index > 0)
                Positioned(
                  left: 14,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _RoundButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: () => _goTo(_index - 1),
                    ),
                  ),
                ),
              if (_index < _items.length - 1)
                Positioned(
                  right: 14,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: _RoundButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: () => _goTo(_index + 1),
                    ),
                  ),
                ),
              Positioned(
                top: topInset + 12,
                left: 16,
                child: _RoundButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'edit this memory',
                  onTap: _editCurrent,
                ),
              ),
              Positioned(
                top: topInset + 12,
                right: 16,
                child: _RoundButton(
                  icon: Icons.close_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: bottomInset + 16,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _CaptionCard(
                        key: ValueKey(item.id),
                        item: item,
                        index: _index + 1,
                        total: _items.length,
                      ),
                    ),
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

class _ViewerImage extends StatelessWidget {
  const _ViewerImage({required this.item});

  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 72, 20, 150),
      child: Center(
        child: InteractiveViewer(
          boundaryMargin: const EdgeInsets.all(24),
          minScale: 0.5,
          maxScale: 4,
          child: Hero(
            tag: item.id,
            child: item.imageUrl.startsWith('http')
                ? Image.network(
                    item.imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) =>
                        progress == null ? child : const _ViewerLoading(),
                    errorBuilder: (context, error, stackTrace) =>
                        const _ViewerError(),
                  )
                : Image.file(
                    File(item.imageUrl),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const _ViewerError(),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CaptionCard extends StatelessWidget {
  const _CaptionCard({
    super.key,
    required this.item,
    required this.index,
    required this.total,
  });

  final GalleryItem item;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final message = item.message.isEmpty ? 'a little moment' : item.message;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '“$message”',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.caveat(
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                shortDate(item.memoryDate),
                style: GoogleFonts.quicksand(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
              const Spacer(),
              Text(
                '$index / $total',
                style: GoogleFonts.quicksand(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkFaint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Icon(icon, color: AppColors.paper, size: 24),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _ViewerLoading extends StatelessWidget {
  const _ViewerLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: AppColors.paper,
        ),
      ),
    );
  }
}

class _ViewerError extends StatelessWidget {
  const _ViewerError();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image, size: 72, color: Colors.white54),
          SizedBox(height: 12),
          Text(
            'image failed to load',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
