class GalleryItem {
  final String id;
  final String imageUrl; // public URL to view the file (if bucket public)
  final String message;

  /// The day the memory happened (date only, local time).
  final DateTime memoryDate;

  /// When the memory was uploaded, used to tie-break same-day memories.
  final DateTime addedAt;

  const GalleryItem({
    required this.id,
    required this.imageUrl,
    required this.message,
    required this.memoryDate,
    required this.addedAt,
  });
}
