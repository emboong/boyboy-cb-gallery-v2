import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../utils/formats.dart';
import '../common/doodles.dart';
import '../common/tape_strip.dart';

/// A taped polaroid card with a handwritten caption and a hover lift.
class PolaroidCard extends StatefulWidget {
  const PolaroidCard({
    super.key,
    required this.imagePath,
    required this.message,
    required this.memoryDate,
    required this.onTap,
    required this.tapeColor,
    this.heroTag,
    this.tilt = 0,
    this.imageHeight = 260,
  });

  final String imagePath;
  final String message;
  final DateTime memoryDate;
  final VoidCallback onTap;
  final Color tapeColor;
  final String? heroTag;
  final double tilt;
  final double imageHeight;

  @override
  State<PolaroidCard> createState() => _PolaroidCardState();
}

class _PolaroidCardState extends State<PolaroidCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final angle = _hovered ? 0.0 : widget.tilt;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedRotation(
        turns: angle / 360,
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOut,
        child: AnimatedScale(
          scale: _hovered ? 1.02 : 1,
          duration: const Duration(milliseconds: 190),
          curve: Curves.easeOut,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink
                          .withValues(alpha: _hovered ? 0.18 : 0.10),
                      blurRadius: _hovered ? 30 : 22,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: SizedBox(
                            height: widget.imageHeight,
                            width: double.infinity,
                            child: Hero(
                              tag: widget.heroTag ?? widget.imagePath,
                              child: _buildImage(),
                            ),
                          ),
                        ),
                        Positioned(
                          top: -12,
                          child: TapeStrip(
                            color: widget.tapeColor,
                            width: 72,
                            height: 20,
                            angle: -4,
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: AnimatedOpacity(
                            opacity: _hovered ? 1 : 0,
                            duration: const Duration(milliseconds: 150),
                            child: const _ViewPill(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        widget.message.isEmpty
                            ? 'a little moment'
                            : widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.caveat(
                          fontSize: 20,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.favorite,
                            size: 10,
                            color: AppColors.blushDeep,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            shortDate(widget.memoryDate).toUpperCase(),
                            style: GoogleFonts.quicksand(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: AppColors.inkSoft,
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
      ),
    );
  }

  Widget _buildImage() {
    final path = widget.imagePath;
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const _CardImagePlaceholder(showLoader: true),
        errorBuilder: (context, error, stackTrace) =>
            const _CardImagePlaceholder(),
      );
    }
    if (path.isNotEmpty) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const _CardImagePlaceholder(),
      );
    }
    return const _CardImagePlaceholder();
  }
}

class _CardImagePlaceholder extends StatelessWidget {
  const _CardImagePlaceholder({this.showLoader = false});

  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.paperDeep,
      child: Center(
        child: showLoader
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : const HeartDoodle(size: 34, color: AppColors.inkFaint),
      ),
    );
  }
}

class _ViewPill extends StatelessWidget {
  const _ViewPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.open_in_full_rounded,
            size: 11,
            color: AppColors.paper,
          ),
          const SizedBox(width: 5),
          Text(
            'view',
            style: GoogleFonts.quicksand(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.paper,
            ),
          ),
        ],
      ),
    );
  }
}
