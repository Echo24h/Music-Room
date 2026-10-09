import 'package:meta/meta.dart';
import '../annotations/hydration_annotation.dart';

// ============================================================================
// ARCHITECTURAL OVERVIEW: ASSET PERSISTENCE & COORDINATION CONTRACTS
// ============================================================================
//
// Binary assets (artwork, avatars, audio waveforms, cached documents) represent
// heavy payload boundaries (`PayloadWeight.heavyBlob`). Unlike scalar database
// columns, their payloads are never stored directly inside SQLite rows.
//
// Instead, the asset subsystem relies on a three-tier separation of concerns:
//
// 1. IAssetStorageRepository (Filesystem Tier):
//    Handles disk file operations: directories, content hashing (MD5/SHA),
//    MIME/extension mapping, and safe deletions.
//
// 2. IAssetHydrationDao (SQLite Metadata & Queue Tier):
//    Persists pointers to local files, transitions row-level
//    hydration states, and updates `hydration_queue` statuses.
//
// 3. IAssetDownloadCoordinator (Orchestration Tier):
//    The high-level bridge used by workers and UI engines. Orchestrates HTTP
//    fetching, routing to image servers, file writes, previous asset
//    invalidation, and database pointer updates. Server-pushed events
//    (via WebSocket/Chihuahua) trigger asset hydration reactively without ETags.
// ============================================================================

// ============================================================================
// Alias:
// ============================================================================

/// Callback invoked during asset downloads with chunk progress.
typedef AssetDownloadProgress =
    void Function(int receivedBytes, int totalBytes);

// ============================================================================
// Filesystem Asset Contract:
// ============================================================================

/// Contract for disk operations associated with binary asset hydration.
abstract interface class IAssetStorageRepository {
  /// Writes downloaded bytes to disk using deterministic hashing and extension resolution.
  ///
  /// Returns a record containing the relative file path and calculated content hash.
  @visibleForTesting
  Future<({String relativePath, String contentHash})> saveAssetBytes({
    required String subDirectory,
    required String recordId,
    required List<int> bytes,
    String? contentType,
    String? urlPath,
  });

  /// Streams downloaded bytes directly to a temporary disk file, computing
  /// content hash incrementally, and atomically renames the file upon completion.
  Future<({String relativePath, String contentHash})> saveAssetStream({
    required String subDirectory,
    required String recordId,
    required Stream<List<int>> byteStream,
    int? contentLength,
    String? contentType,
    String? urlPath,
    AssetDownloadProgress? onProgress,
  });

  /// Deletes a file at [relativePath] if it exists. Suppresses deletion errors.
  Future<void> deleteAsset(String relativePath);

  /// Resolves an absolute filesystem path for local file operations.
  String getAbsolutePath(String relativePath);

  /// Updates the access / last modified timestamp of an asset file to track recency.
  Future<void> touchAsset(String relativePath);

  /// Lists all stored asset files in [subDirectory] with size and timestamp metadata.
  Future<List<({String relativePath, int sizeBytes, DateTime lastModified})>>
  listAssetFiles(String subDirectory);
}

// ============================================================================
// Database Asset Contract:
// ============================================================================

/// Contract for SQLite transactions and queries backing binary asset tracking.
abstract interface class IAssetHydrationDao {
  /// Reads the current local disk path stored for a given record field.
  ///
  /// Returns `null` if the record has not yet been hydrated with a local file.
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  });

  /// Atomically persists the local asset relative path and updates
  /// the row's hydration status in SQLite while closing the associated queue entry.
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  });

  /// Marks a specific record field task in `hydration_queue` as completed (`status = done`).
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  });

  /// Resets the asset pointer for [relativePath] back to `NULL` across all registered tables.
  Future<void> clearAssetPointer({required String relativePath});

  /// Retrieves the set of all relative paths currently referenced across SQLite tables.
  Future<Set<String>> fetchAllActiveAssetPaths();
}

// ========================================================================================
//  Asset Coordinator Contract (Redirect to either the FileSystem or the Databse contract):
// ========================================================================================

/// Contract for orchestrating remote binary downloads, disk caching, and SQLite metadata updates.
abstract interface class IAssetDownloadCoordinator {
  /// Executes full asset acquisition and persistence for a specific entity record.
  ///
  /// Pipeline steps:
  /// 1. Sends an HTTP GET request to stream binary bytes from [remoteUrl].
  /// 2. Streams binary response bytes to disk via [IAssetStorageRepository].
  /// 3. Reads previous local path to identify replaced assets.
  /// 4. Commits the new local relative path via [IAssetHydrationDao].
  /// 5. Evicts the obsolete predecessor file from disk if the path changed.
  Future<void> hydrateAsset({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String remoteUrl,
    String subDirectory,
    AssetDownloadProgress? onProgress,
  });
}

// ========================================================================================
//  Asset Event & Listener Contracts:
// ========================================================================================

/// Strongly-typed event payload notifying that a binary asset was updated on the server.
class AssetUpdateNotification {
  /// The SQLite table hosting the asset pointer (e.g. `'user_profiles'`).
  final String table;

  /// Primary key of the modified record (e.g. the friend's user ID).
  final String recordId;

  /// Target column field representation.
  final DatabaseField field;

  /// Remote URL or server path where the updated asset can be downloaded.
  final String remoteUrl;

  /// Optional semantic sub-directory override (e.g. `'avatars'`, `'covers'`).
  final String? subDirectory;

  /// Raw header metadata forwarded from the server event.
  final Map<String, String> metadata;

  const AssetUpdateNotification({
    required this.table,
    required this.recordId,
    required this.field,
    required this.remoteUrl,
    this.subDirectory,
    this.metadata = const {},
  });

  @override
  String toString() =>
      'AssetUpdateNotification(table: $table, recordId: $recordId, field: ${field.columnName}, remoteUrl: $remoteUrl, subDirectory: $subDirectory)';
}

/// Pluggable parsing strategy converting transport frames into [AssetUpdateNotification].
abstract interface class IAssetEventParser<T> {
  AssetUpdateNotification? parse(T event);
}

/// Contract for real-time asset change observers.
abstract interface class IAssetEventListener {
  /// Observable stream of parsed asset notifications.
  Stream<AssetUpdateNotification> get onAssetUpdateStream;

  /// Begins listening to real-time events.
  void startListening([Stream<dynamic>? eventStream]);

  /// Halts event listening.
  void stopListening();

  /// Releases resources and closes streams.
  Future<void> dispose();
}
