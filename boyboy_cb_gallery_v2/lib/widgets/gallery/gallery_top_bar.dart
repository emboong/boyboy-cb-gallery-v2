import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../common/pill_button.dart';

/// Sticky scrapbook header with brand, search, sort and add actions.
class GalleryTopBar extends StatelessWidget {
  const GalleryTopBar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.newestFirst,
    required this.onToggleSort,
    required this.onAdd,
    required this.searchOpen,
    required this.onToggleSearch,
    required this.onClearSearch,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool newestFirst;
  final VoidCallback onToggleSort;
  final VoidCallback onAdd;
  final bool searchOpen;
  final VoidCallback onToggleSearch;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final compact = AppLayout.screenWidth(context) < 720;
    final pad = AppLayout.sidePadding(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.96),
        border: const Border(bottom: BorderSide(color: AppColors.paperLine)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const _BrandMark(),
                if (!compact) ...[
                  const SizedBox(width: 28),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _SearchField(
                          controller: searchController,
                          onChanged: onSearchChanged,
                          onClear: onClearSearch,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _SortButton(
                    newestFirst: newestFirst,
                    onPressed: onToggleSort,
                  ),
                  const SizedBox(width: 12),
                  PillButton(
                    onPressed: onAdd,
                    label: 'add memory',
                    icon: Icons.add_rounded,
                    height: 44,
                  ),
                ] else ...[
                  const Spacer(),
                  IconButton(
                    tooltip: searchOpen ? 'close search' : 'search',
                    onPressed: onToggleSearch,
                    icon: Icon(
                      searchOpen
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  IconButton(
                    tooltip: newestFirst ? 'newest first' : 'oldest first',
                    onPressed: onToggleSort,
                    icon: const Icon(
                      Icons.swap_vert_rounded,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'add memory',
                    onPressed: onAdd,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: AppColors.paper,
                    ),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ],
            ),
            if (compact && searchOpen)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _SearchField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  onClear: onClearSearch,
                  autofocus: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'B',
          style: GoogleFonts.fraunces(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.favorite, size: 13, color: AppColors.blushDeep),
        ),
        Text(
          'C',
          style: GoogleFonts.fraunces(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          autofocus: autofocus,
          textInputAction: TextInputAction.search,
          style: GoogleFonts.quicksand(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'search our moments…',
            hintStyle: GoogleFonts.quicksand(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.inkFaint,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 19,
              color: AppColors.inkSoft,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'clear',
                    onPressed: onClear,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.inkSoft,
                    ),
                  ),
            filled: true,
            fillColor: AppColors.paperDeep,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(
                color: AppColors.blush,
                width: 1.2,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.newestFirst, required this.onPressed});

  final bool newestFirst;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.swap_vert_rounded, size: 18),
      label: Text(newestFirst ? 'newest' : 'oldest'),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.inkSoft,
        textStyle: GoogleFonts.quicksand(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
