import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Concrete implementation of [IAssetStorageRepository] handling local filesystem operations.
///
/// Features:
/// * Zero-RAM streaming persistence with atomic file rename.
/// * MD5 content hash deduplication in file names.
/// * Safe error suppression on deletion/touch to avoid breaking SQLite transactions.
class LocalAssetStorageRepository implements IAssetStorageRepository {
  final Directory _baseDir;

  LocalAssetStorageRepository(this._baseDir);

  // ===========================================================================
  // ABSOLUTE PATH RESOLUTION
  // ===========================================================================

  /// Converts a relative storage path (e.g. `images/user_1.png`) into an absolute filesystem path.
  @override
  String getAbsolutePath(String relativePath) => p.join(_baseDir.path, relativePath);

  // ===========================================================================
  // ASSET MUTATION & PERSISTENCE
  // ===========================================================================

  /// Writes in-memory byte buffer to disk under [subDirectory] and returns relative path and hash.
  @override
  @visibleForTesting
  Future<({String relativePath, String contentHash})> saveAssetBytes({
    required String subDirectory,
    required String recordId,
    required List<int> bytes,
    String? contentType,
    String? urlPath,
  }) async {
    // Step 1: Compute MD5 content digest and infer extension
    final contentHash = _computeContentHash(bytes);
    final extension = _resolveExtension(contentType, urlPath ?? '');

    // Step 2: Compose canonical relative path
    final relativePath = _buildRelativePath(
      subDirectory: subDirectory,
      recordId: recordId,
      contentHash: contentHash,
      extension: extension,
    );

    // Step 3: Ensure parent directory exists and flush bytes to disk
    final targetFile = File(getAbsolutePath(relativePath));
    await _ensureDirectoryExists(targetFile.parent);
    await targetFile.writeAsBytes(bytes, flush: true);

    return (relativePath: relativePath, contentHash: contentHash);
  }

  /// Streams incoming binary bytes directly to disk with zero RAM buffering.
  ///
  /// Writes chunks to a temporary `.tmp` file, computes the MD5 hash from disk,
  /// and atomically renames the temporary file to its final destination.
  @override
  Future<({String relativePath, String contentHash})> saveAssetStream({
    required String subDirectory,
    required String recordId,
    required Stream<List<int>> byteStream,
    int? contentLength,
    String? contentType,
    String? urlPath,
    AssetDownloadProgress? onProgress,
  }) async {
    // Step 1: Create temporary file destination
    final tempRelativePath = p.join(subDirectory, '$recordId.tmp');
    final tempFile = File(getAbsolutePath(tempRelativePath));
    await _ensureDirectoryExists(tempFile.parent);

    try {
      // Step 2: Stream chunks directly into disk sink with progress tracking
      final sink = tempFile.openWrite();
      var receivedBytes = 0;

      await for (final chunk in byteStream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (onProgress != null && contentLength != null) {
          onProgress(receivedBytes, contentLength);
        }
      }

      await sink.flush();
      await sink.close();

      // Step 3: Compute digest by streaming from disk without loading full file into memory
      final digest = await md5.bind(tempFile.openRead()).first;
      final contentHash = digest.toString();
      final extension = _resolveExtension(contentType, urlPath ?? '');

      // Step 4: Resolve target relative path with content hash
      final relativePath = _buildRelativePath(
        subDirectory: subDirectory,
        recordId: recordId,
        contentHash: contentHash,
        extension: extension,
      );

      final targetFile = File(getAbsolutePath(relativePath));
      await _ensureDirectoryExists(targetFile.parent);

      // Step 5: Atomically commit file (or clean up duplicate)
      if (await targetFile.exists()) {
        await tempFile.delete();
      } else {
        await tempFile.rename(targetFile.path);
      }

      return (relativePath: relativePath, contentHash: contentHash);
    } catch (e) {
      // Step 6: Clean up dangling temporary file on stream failure
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  // ===========================================================================
  // ASSET DELETION & CLEANUP
  // ===========================================================================

  /// Deletes the local asset file at [relativePath] if it exists.
  ///
  /// Suppresses filesystem errors to prevent rolling back completed database transactions.
  @override
  Future<void> deleteAsset(String relativePath) async {
    final file = File(getAbsolutePath(relativePath));
    if (await file.exists()) {
      try {
        await file.delete();
      } catch (_) {
        // Suppress filesystem errors to avoid rolling back completed database updates
      }
    }
  }

  /// Updates the last modified timestamp of [relativePath] to mark recent access.
  @override
  Future<void> touchAsset(String relativePath) async {
    final file = File(getAbsolutePath(relativePath));
    if (await file.exists()) {
      try {
        await file.setLastModified(DateTime.now());
      } catch (_) {
        // Suppress OS timestamp update errors
      }
    }
  }

  // ===========================================================================
  // DIRECTORY INSPECTION
  // ===========================================================================

  /// Recursively lists all non-temporary asset files under [subDirectory].
  @override
  Future<List<({String relativePath, int sizeBytes, DateTime lastModified})>> listAssetFiles(
    String subDirectory,
  ) async {
    final dir = Directory(getAbsolutePath(subDirectory));
    if (!await dir.exists()) return [];

    final result = <({String relativePath, int sizeBytes, DateTime lastModified})>[];
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File && !entity.path.endsWith('.tmp')) {
        final stat = await entity.stat();
        final rel = p.relative(entity.path, from: _baseDir.path);
        result.add((relativePath: rel, sizeBytes: stat.size, lastModified: stat.modified));
      }
    }
    return result;
  }

  // ===========================================================================
  // PRIVATE FILE SYSTEM & HASHING HELPERS
  // ===========================================================================

  /// Calculates the hexadecimal MD5 digest string for payload bytes.
  String _computeContentHash(List<int> bytes) => md5.convert(bytes).toString();

  /// Composes a standardized relative file path.
  String _buildRelativePath({
    required String subDirectory,
    required String recordId,
    required String contentHash,
    required String extension,
  }) {
    final filename = '$recordId${MimeConstants.fileKeySeparator}$contentHash$extension';
    return p.join(subDirectory, filename);
  }

  /// Verifies that the enclosing folder exists or recursively creates it.
  Future<void> _ensureDirectoryExists(Directory directory) async {
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  }

  /// Infers the appropriate file extension from the Content-Type header or URL fallback.
  String _resolveExtension(String? contentType, String urlPath) {
    if (contentType != null) {
      if (contentType.contains(MimeConstants.mimeWebp)) return MimeConstants.extWebp;
      if (contentType.contains(MimeConstants.mimeJpeg)) return MimeConstants.extJpg;
      if (contentType.contains(MimeConstants.mimePng)) return MimeConstants.extPng;
      if (contentType.contains(MimeConstants.mimeAvif)) return MimeConstants.extAvif;
      if (contentType.contains(MimeConstants.mimeWav)) return MimeConstants.extWav;
    }

    final urlExt = p.extension(urlPath);
    return urlExt.isNotEmpty ? urlExt : MimeConstants.extBin;
  }
}