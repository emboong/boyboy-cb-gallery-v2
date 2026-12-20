import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../model/data_model.dart';
import '../../theme/app_colors.dart';
import '../common/doodles.dart';
import '../common/tape_strip.dart';

/// A taped, slightly rotated collage of the latest photos.
class PhotoCollage extends StatelessWidget {
  const PhotoCollage({super.key, required this.items});

  final List<GalleryItem> items;

  @override
  Widget build(BuildContext context) {
    final photos = items.take(3).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final wide = w >= 420;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: w * 0.02,
              top: h * 0.14,
              child: _CollagePhoto(
                width: w * (wide ? 0.54 : 0.56),
                angle: -4,
                tapeColor: AppColors.butter,
                imageUrl: photos.isNotEmpty ? photos[0].imageUrl : null,
                message:
                    photos.isNotEmpty ? photos[0].message : 'our first memory',
              ),
            ),
            Positioned(
              right: w * 0.0,
              top: h * 0.02,
              child: _CollagePhoto(
                width: w * (wide ? 0.40 : 0.38),
                angle: 3.5,
                tapeColor: AppColors.blush,
                imageUrl: photos.length > 1 ? photos[1].imageUrl : null,
                message: photos.length > 1 ? photos[1].message : 'something silly',
              ),
            ),
            Positioned(
              right: w * 0.05,
              bottom: h * 0.02,
              child: _CollagePhoto(
                width: w * (wide ? 0.42 : 0.40),
                angle: -2.5,
                tapeColor: AppColors.sage,
                imageUrl: photos.length > 2 ? photos[2].imageUrl : null,
                message: photos.length > 2 ? photos[2].message : 'a good day',
              ),
            ),
            Positioned(
              left: 0,
              bottom: h * 0.03,
              child: const SparkleDoodle(
                size: 26,
                color: AppColors.blushDeep,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CollagePhoto extends StatelessWidget {
  const _CollagePhoto({
    required this.width,
    required this.angle,
    required this.tapeColor,
    required this.imageUrl,
    required this.message,
  });

  final double width;
  final double angle;
  final Color tapeColor;
  final String? imageUrl;
  final String message;

  @override
  Widget build(BuildContext context) {
    final imageHeight = width * 0.82;
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.13),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    width: double.infinity,
                    height: imageHeight,
                    child: _image(),
                  ),
                ),
                Positioned(
                  top: -13,
                  child: TapeStrip(
                    color: tapeColor,
                    width: width * 0.42,
                    height: 20,
                    angle: -4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message.isEmpty ? 'a little moment' : message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.caveat(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image() {
    final url = imageUrl;
    if (url == null || url.isEmpty) return _placeholder();
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _placeholder(),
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
      color: tapeColor.withValues(alpha: 0.35),
      child: Center(
        child: HeartDoodle(
          size: width * 0.22,
          color: AppColors.inkSoft.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
