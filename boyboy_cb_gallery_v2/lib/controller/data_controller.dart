import 'dart:io' as io;

import 'package:appwrite/appwrite.dart';
import 'package:boyboy_cb_gallery_v2/connection/db_connect.dart';
import 'package:boyboy_cb_gallery_v2/model/data_model.dart';
import 'package:boyboy_cb_gallery_v2/utils/formats.dart';
import 'package:flutter/foundation.dart';

class GalleryController extends ChangeNotifier {
  // Appwrite clients
  late final Client _client;
  late final Databases _db;
  late final Storage _storage;

  final List<GalleryItem> _items = [];
  List<GalleryItem> get items => List.unmodifiable(_items);

  bool _loading = false;
  bool get loading => _loading;

  GalleryController() {
    _client = Client()
      ..setEndpoint(AppwriteConfig.endpoint)
      ..setProject(AppwriteConfig.projectId);
    _db = Databases(_client);
    _storage = Storage(_client);
  }

  DateTime get _today => dateOnly(DateTime.now());

  /// Stores the memory day at noon UTC so the calendar date is stable
  /// across timezones.
  String _encodeMemoryDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day, 12).toIso8601String();

  /// Reads the memory day from the `date` attribute.
  ///
  /// Legacy documents stored local wall-clock time as UTC; using the UTC
  /// calendar components preserves their original day. New documents store
  /// the selected day at noon UTC, which decodes to the same calendar day.
  DateTime _decodeMemoryDate(String? raw, String createdAtIso) {
    final parsed = DateTime.tryParse(raw ?? '');
    final fallback =
        DateTime.tryParse(createdAtIso)?.toLocal() ?? DateTime.now();
    return dateOnly(parsed ?? fallback);
  }

  void _validateMemoryDate(DateTime date) {
    if (date.isAfter(_today)) {
      throw Exception('A memory date cannot be in the future');
    }
  }

  /// Helper to build a public View URL for a file.
  String _buildFileViewUrl(String fileId) {
    // Keep /v1. Only trim trailing slash.
    final ep = AppwriteConfig.endpoint.replaceFirst(RegExp(r'/$'), '');
    final url =
        '$ep/storage/buckets/${AppwriteConfig.bucketId}/files/$fileId/view'
        '?project=${AppwriteConfig.projectId}';
    debugPrint('Image URL: $url');
    return url;
  }

  Future<void> loadItems() async {
    _loading = true;
    notifyListeners();

    try {
      debugPrint('Loading items from database...');
      debugPrint('Database ID: ${AppwriteConfig.databaseId}');
      debugPrint('Collection ID: ${AppwriteConfig.collectionId}');

      final res = await _db.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        queries: [
          Query.orderDesc('\$createdAt'),
          Query.limit(100),
        ],
      );

      debugPrint('Retrieved ${res.documents.length} documents');

      _items
        ..clear()
        ..addAll(res.documents.map((d) {
          final fileId = d.data['image'] as String? ?? '';
          debugPrint('Processing document with fileId: $fileId');

          final url = AppwriteConfig.bucketIsPublic
              ? _buildFileViewUrl(fileId)
              : ''; // (If not public, you'll render bytes another way)

          debugPrint('Generated image URL: $url');

          final memoryDate = _decodeMemoryDate(
            d.data['date'] as String?,
            d.$createdAt,
          );
          final addedAt =
              DateTime.tryParse(d.$createdAt)?.toLocal() ?? DateTime.now();

          return GalleryItem(
            id: d.$id, // This is the document ID from Appwrite
            imageUrl: url,
            message: d.data['message'] as String? ?? '',
            memoryDate: memoryDate,
            addedAt: addedAt,
          );
        }));

      debugPrint('Items loaded successfully: ${_items.length} items');
    } catch (e) {
      debugPrint('loadItems error: $e');
      debugPrint('Error type: ${e.runtimeType}');
      if (e is AppwriteException) {
        debugPrint('Appwrite error code: ${e.code}');
        debugPrint('Appwrite error message: ${e.message}');
        debugPrint('Appwrite error response: ${e.response}');
      }
      // Don't rethrow here as this is called during initialization
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Creates: 1) file in Storage  2) document in Database  3) refresh list
  Future<void> addItem({
    required String message,
    required DateTime memoryDate,
    io.File? imageFile,
    Uint8List? imageBytes,
    String? filename,
  }) async {
    final date = dateOnly(memoryDate);
    _loading = true;
    notifyListeners();

    try {
      // Validate inputs
      if (message.trim().isEmpty) {
        throw Exception('Message cannot be empty');
      }
      _validateMemoryDate(date);

      if (imageFile == null && imageBytes == null) {
        throw Exception('Image file or bytes must be provided');
      }

      debugPrint('Starting addItem process...');
      debugPrint('Message: $message');
      debugPrint('Memory date: $date');
      debugPrint('ImageFile: ${imageFile?.path}');
      debugPrint('ImageBytes: ${imageBytes?.length} bytes');
      debugPrint('Filename: $filename');

      // Choose the right InputFile depending on platform
      final InputFile inputFile = (kIsWeb || imageFile == null)
          ? InputFile.fromBytes(
              bytes: imageBytes!, // must not be null on web
              filename: filename ?? 'upload.jpg',
            )
          : InputFile.fromPath(
              path: imageFile.path,
              filename: filename ?? imageFile.uri.pathSegments.last,
            );

      debugPrint('Created InputFile: ${inputFile.filename}');

      // Step 1: Upload file to storage
      debugPrint('Uploading file to storage...');
      final file = await _storage.createFile(
        bucketId: AppwriteConfig.bucketId,
        fileId: ID.unique(),
        file: inputFile,
      );
      debugPrint('File uploaded successfully: ${file.$id}');

      // Step 2: Create document in database
      debugPrint('Creating document in database...');
      final documentId = ID.unique();
      final document = await _db.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        documentId: documentId,
        data: {
          'id': documentId,
          'message': message,
          'image': file.$id,
          'date': _encodeMemoryDate(date),
        },
      );
      debugPrint('Document created successfully: ${document.$id}');

      // Step 3: Refresh the list
      debugPrint('Refreshing items list...');
      await loadItems();
      debugPrint('addItem completed successfully');
    } catch (e) {
      debugPrint('addItem error: $e');
      debugPrint('Error type: ${e.runtimeType}');
      if (e is AppwriteException) {
        debugPrint('Appwrite error code: ${e.code}');
        debugPrint('Appwrite error message: ${e.message}');
        debugPrint('Appwrite error response: ${e.response}');
      }
      throw Exception(_friendlyMessage(e));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Updates the message and memory date of an existing document.
  Future<void> updateItem({
    required GalleryItem item,
    required String message,
    required DateTime memoryDate,
  }) async {
    final date = dateOnly(memoryDate);
    _loading = true;
    notifyListeners();

    try {
      if (message.trim().isEmpty) {
        throw Exception('Message cannot be empty');
      }
      _validateMemoryDate(date);

      debugPrint('Updating document ${item.id}...');
      await _db.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        documentId: item.id,
        data: {
          'message': message.trim(),
          'date': _encodeMemoryDate(date),
        },
      );
      debugPrint('Document updated successfully');

      await loadItems();
    } catch (e) {
      debugPrint('updateItem error: $e');
      debugPrint('Error type: ${e.runtimeType}');
      if (e is AppwriteException) {
        debugPrint('Appwrite error code: ${e.code}');
        debugPrint('Appwrite error message: ${e.message}');
      }
      throw Exception(_friendlyMessage(e));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String _friendlyMessage(Object error) {
    if (error is AppwriteException) {
      switch (error.code) {
        case 400:
          return 'Document structure error. Please check your Appwrite collection schema.';
        case 401:
          return 'Authentication failed. Please check your Appwrite configuration.';
        case 403:
          return 'Permission denied. Make sure the collection allows create/update for guests in Appwrite.';
        case 404:
          return 'Database, collection, or bucket not found. Please verify your Appwrite configuration.';
        case 409:
          return 'A document with this ID already exists. Please try again.';
        case 413:
          return 'File is too large. Please choose a smaller image.';
        case 429:
          return 'Too many requests. Please wait a moment and try again.';
        default:
          return 'Appwrite error: ${error.message}';
      }
    }

    final text = error.toString();
    if (text.contains('permission')) {
      return 'Permission denied. Make sure the collection allows create/update for guests in Appwrite.';
    }
    if (text.contains('network')) {
      return 'Network error. Please check your internet connection and try again.';
    }
    const prefix = 'Exception: ';
    if (text.startsWith(prefix)) {
      return text.substring(prefix.length);
    }
    return 'An error occurred while saving the memory';
  }

  /// Optional: delete an item (if you add a delete button later)
  Future<void> deleteItem(GalleryItem item, {String? imageId}) async {
    _loading = true;
    notifyListeners();
    try {
      await _db.deleteDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        documentId: item.id,
      );
      if (imageId != null) {
        await _storage.deleteFile(
          bucketId: AppwriteConfig.bucketId,
          fileId: imageId,
        );
      }
      await loadItems();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Test the Appwrite connection and permissions
  Future<Map<String, dynamic>> testConnection() async {
    try {
      debugPrint('Testing Appwrite connection...');

      // Test database connection
      final dbTest = await _db.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.collectionId,
        queries: [Query.limit(1)],
      );
      debugPrint('Database connection: SUCCESS');

      // Test storage connection
      final storageTest = await _storage.listFiles(
        bucketId: AppwriteConfig.bucketId,
        queries: [Query.limit(1)],
      );
      debugPrint('Storage connection: SUCCESS');

      return {
        'success': true,
        'database': 'Connected',
        'storage': 'Connected',
        'documentCount': dbTest.total,
        'fileCount': storageTest.total,
      };
    } catch (e) {
      debugPrint('Connection test failed: $e');
      if (e is AppwriteException) {
        return {
          'success': false,
          'error': 'Appwrite Error',
          'code': e.code,
          'message': e.message,
        };
      }
      return {
        'success': false,
        'error': 'Unknown Error',
        'message': e.toString(),
      };
    }
  }
}
