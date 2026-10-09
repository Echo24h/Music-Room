import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Scans local asset storage directories against active SQLite database pointers
/// and permanently deletes unreferenced ("orphan") files.
///
/// Ensures local storage stays clean and doesn't leak disk space when entities
/// are deleted, updated, or replaced.
class AssetOrphanCleaner {
  final IAssetStorageRepository storage;
  final IAssetHydrationDao dao;
  final HydrationLogger logger;

  AssetOrphanCleaner({
    required this.storage,
    required this.dao,
    HydrationLogger? logger,
  }) : logger = logger ?? HydrationLogger.shared;

  // ===========================================================================
  // ORPHAN RECONCILIATION & PURGE
  // ===========================================================================

  /// Identifies and purges unreferenced asset files stored under [subDirectory].
  ///
  /// Returns the total number of bytes reclaimed from disk.
  Future<int> cleanOrphans({
    String subDirectory = HttpHeaderConstants.defaultSubDir,
  }) async {
    // Step 1: Discover all asset files currently present in storage directory
    final diskFiles = await storage.listAssetFiles(subDirectory);
    if (diskFiles.isEmpty) return 0;

    // Step 2: Query active asset path pointers currently recorded across SQLite tables
    final activePaths = await dao.fetchAllActiveAssetPaths();

    // Step 3: Filter files to identify orphans (dangling files not referenced by any record)
    final orphans = diskFiles.where((f) => !activePaths.contains(f.relativePath)).toList();
    if (orphans.isEmpty) return 0;

    _logOrphansFound(orphans.length);

    // Step 4: Permanently delete each orphan file and tally reclaimed space
    var reclaimedBytes = 0;
    var deletedCount = 0;

    for (final orphan in orphans) {
      await storage.deleteAsset(orphan.relativePath);
      reclaimedBytes += orphan.sizeBytes;
      deletedCount++;
    }

    _logCleanupSuccess(deletedCount, reclaimedBytes);

    return reclaimedBytes;
  }

  // ===========================================================================
  // PRIVATE LOGGING HELPERS
  // ===========================================================================

  void _logOrphansFound(int orphanCount) {
    logger.info(
      'Asset Storage',
      'Orphan reconciliation: found $orphanCount unreferenced asset files on disk. Cleaning...',
      {'orphanCount': orphanCount},
    );
  }

  void _logCleanupSuccess(int deletedCount, int reclaimedBytes) {
    logger.success(
      'Asset Storage',
      'Orphan cleanup complete: deleted $deletedCount dangling files, reclaimed ${(reclaimedBytes / 1024).toStringAsFixed(1)} KB.',
      {'deletedCount': deletedCount, 'reclaimedBytes': reclaimedBytes},
    );
  }
}
