import 'dart:io' as io;

import 'package:boyboy_cb_gallery_v2/controller/data_controller.dart';
import 'package:boyboy_cb_gallery_v2/model/data_model.dart';
import 'package:boyboy_cb_gallery_v2/utils/formats.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_colors.dart';
import '../common/dashed_box.dart';
import '../common/paper_field.dart';
import '../common/pill_button.dart';
import '../common/tape_strip.dart';

/// Opens the "new page" sheet (or the edit sheet when [existing] is given).
/// Resolves to `true` when a memory was saved.
Future<bool?> showAddMemorySheet(
  BuildContext context,
  GalleryController controller, {
  GalleryItem? existing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AddMemorySheet(
      controller: controller,
      existing: existing,
    ),
  );
}

/// Mobile add button.
class OutlinedFAB extends StatelessWidget {
  const OutlinedFAB({super.key, required this.controller});

  final GalleryController controller;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        showAddMemorySheet(context, controller);
      },
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.paper,
      elevation: 3,
      shape: const CircleBorder(),
      child: const Icon(Icons.add_rounded, size: 30),
    );
  }
}

class _AddMemorySheet extends StatefulWidget {
  const _AddMemorySheet({required this.controller, this.existing});

  final GalleryController controller;
  final GalleryItem? existing;

  @override
  State<_AddMemorySheet> createState() => _AddMemorySheetState();
}

class _AddMemorySheetState extends State<_AddMemorySheet> {
  final _msgCtrl = TextEditingController();
  io.File? _imageFile;
  Uint8List? _imageBytes;
  String? _filename;
  late DateTime _memoryDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _memoryDate = existing?.memoryDate ?? dateOnly(DateTime.now());
    if (existing != null) {
      _msgCtrl.text = existing.message;
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final availableHeight =
        media.size.height - bottomInset - media.padding.top - 12;
    final editing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight:
                availableHeight > 0 ? availableHeight : media.size.height,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.paper,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 40,
                      offset: Offset(0, -8),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  editing ? 'edit this page' : 'a new page',
                                  style: GoogleFonts.fraunces(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  editing
                                      ? 'fix a typo or change the date'
                                      : 'tell the story behind this photo',
                                  style: GoogleFonts.caveat(
                                    fontSize: 19,
                                    color: AppColors.inkSoft,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                const _FieldLabel('the story'),
                                const SizedBox(height: 7),
                                PaperField(
                                  child: TextField(
                                    controller: _msgCtrl,
                                    maxLength: 300,
                                    maxLines: 3,
                                    style: GoogleFonts.quicksand(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.ink,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      hintText:
                                          'what made this moment special?',
                                      hintStyle: GoogleFonts.quicksand(
                                        fontSize: 14,
                                        color: AppColors.inkFaint,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const _FieldLabel('the photo'),
                                const SizedBox(height: 8),
                                _buildPhotoPicker(),
                                const SizedBox(height: 16),
                                const _FieldLabel('the date'),
                                const SizedBox(height: 8),
                                _buildDateField(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PillButton(
                                onPressed: _save,
                                label: 'save',
                                icon: editing
                                    ? Icons.check_rounded
                                    : Icons.favorite,
                                height: 50,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -11,
                left: 0,
                right: 0,
                child: Center(
                  child: TapeStrip(
                    color: AppColors.butter,
                    width: 96,
                    height: 24,
                    angle: -3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    final isToday = isSameDay(_memoryDate, dateOnly(DateTime.now()));
    return SizedBox(
      width: double.infinity,
      child: InkWell(
        onTap: _pickDate,
        borderRadius: BorderRadius.circular(16),
        child: PaperField(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 17,
                  color: AppColors.inkSoft,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    shortDate(_memoryDate),
                    style: GoogleFonts.quicksand(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (isToday) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.blush.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'today',
                      style: GoogleFonts.quicksand(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blushDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                const Icon(
                  Icons.expand_more_rounded,
                  size: 18,
                  color: AppColors.inkFaint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPicker() {
    final existing = widget.existing;
    if (existing != null) {
      final url = existing.imageUrl;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: url.isNotEmpty && url.startsWith('http')
                    ? Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _existingPhotoPlaceholder(),
                      )
                    : _existingPhotoPlaceholder(),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'the photo stays the same',
            style: GoogleFonts.caveat(
              fontSize: 16,
              color: AppColors.inkFaint,
            ),
          ),
        ],
      );
    }

    final hasImage = _imageBytes != null || _imageFile != null;
    if (!hasImage) {
      return InkWell(
        onTap: _pickImage,
        borderRadius: BorderRadius.circular(16),
        child: DashedBox(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.blush.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_a_photo_outlined,
                  color: AppColors.blushDeep,
                  size: 21,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'choose a photo',
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'from your camera roll',
                style: GoogleFonts.caveat(
                  fontSize: 16,
                  color: AppColors.inkFaint,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: _imageBytes != null
                ? Image.memory(
                    _imageBytes!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Image.file(
                    _imageFile!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('choose another'),
        ),
      ],
    );
  }

  Widget _existingPhotoPlaceholder() {
    return Container(
      color: AppColors.paperDeep,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 32,
          color: AppColors.inkFaint,
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final initial = _memoryDate.isAfter(today) ? today : _memoryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'when was this memory?',
      cancelText: 'cancel',
      confirmText: 'pick date',
    );
    if (picked == null || !mounted) return;
    setState(() => _memoryDate = dateOnly(picked));
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (picked != null) {
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          setState(() {
            _imageBytes = bytes;
            _imageFile = null;
            _filename = picked.name;
          });
        } else {
          setState(() {
            _imageFile = io.File(picked.path);
            _imageBytes = null;
            _filename = picked.name;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _save() async {
    final existing = widget.existing;
    final message = _msgCtrl.text.trim();
    final hasNewImage = _imageFile != null || _imageBytes != null;

    if (message.isEmpty || (existing == null && !hasNewImage)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Please select an image and enter a message'
                : 'Please enter a message',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      if (existing == null) {
        await widget.controller.addItem(
          message: message,
          memoryDate: _memoryDate,
          imageFile: _imageFile,
          imageBytes: _imageBytes,
          filename: _filename,
        );
      } else {
        await widget.controller.updateItem(
          item: existing,
          message: message,
          memoryDate: _memoryDate,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Gallery item added successfully!'
                : 'Memory updated!',
          ),
          backgroundColor: const Color(0xFF6FBF8F),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving memory: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.quicksand(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}
