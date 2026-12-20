import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../model/data_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/formats.dart';
import '../common/doodles.dart';
import '../common/tape_strip.dart';

/// Wide editorial banner for the newest memory.
class FeaturedMemory extends StatelessWidget {
  const FeaturedMemory({super.key, required this.item, required this.onTap});

  final GalleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;

        final copy = Padding(
          padding: EdgeInsets.all(wide ? 30 : 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const TapeStrip(
                    color: AppColors.blush,
                    width: 26,
                    height: 12,
                    angle: -4,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LATEST MEMORY',
                    style: GoogleFonts.quicksand(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '“${item.message.isEmpty ? 'a moment worth keeping' : item.message}”',
                style: GoogleFonts.fraunces(
                  fontSize: wide ? 34 : 26,
                  height: 1.2,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.favorite,
                    size: 12,
                    color: AppColors.blushDeep,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    dateTimeLabel(item.createdAt),
                    style: GoogleFonts.quicksand(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
              if (wide) ...[
                const SizedBox(height: 24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'open this memory',
                      style: GoogleFonts.caveat(
                        fontSize: 19,
                        color: AppColors.blushDeep,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.blushDeep,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );

        final image = ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.expand(child: _MemoryImage(url: item.imageUrl)),
        );

        final content = wide
            ? SizedBox(
                height: 380,
                child: Row(
                  children: [
                    Expanded(
                      flex: 11,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: image,
                      ),
                    ),
                    Expanded(flex: 9, child: copy),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                    child: SizedBox(height: 260, child: image),
                  ),
                  copy,
                ],
              );

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.10),
                    blurRadius: 26,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  content,
                  Positioned(
                    top: 0,
                    right: 32,
                    child: TapeStrip(
                      color: AppColors.butter,
                      width: 84,
                      height: 24,
                      angle: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MemoryImage extends StatelessWidget {
  const _MemoryImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _loading(),
      );
    }
    return Image.file(
      File(url),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.paperDeep,
      child: const Center(
        child: HeartDoodle(size: 44, color: AppColors.inkFaint),
      ),
    );
  }

  Widget _loading() {
    return Container(
      color: AppColors.paperDeep,
      child: const Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
    );
  }
}
