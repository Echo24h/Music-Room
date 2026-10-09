import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Evaluates cached binary asset footprint against [AssetQuotaPolicy] and
/// prunes least recently used (LRU) files until storage drops below the target threshold.
///
/// Prevents device disk exhaustion by evicting older binary assets when
/// quota thresholds are crossed while resetting corresponding SQLite pointers.
class AssetLruCachePruner {
  final IAssetStorageRepository storage;
  final IAssetHydrationDao dao;
  final AssetQuotaPolicy policy;
  final HydrationLogger logger;

  AssetLruCachePruner({
    required this.storage,
    required this.dao,
    this.policy = const AssetQuotaPolicy(),
    HydrationLogger? logger,
  }) : logger = logger ?? HydrationLogger.shared;

  // ===========================================================================
  // LRU EVICTION & QUOTA ENFORCEMENT
  // ===========================================================================

  /// Evaluates total disk usage in [subDirectory] and evicts LRU files if exceeding quota.
  ///
  /// Returns the total number of bytes reclaimed from disk.
  Future<int> pruneToQuota({
    String subDirectory = HttpHeaderConstants.defaultSubDir,
  }) async {
    // Step 1: Discover all asset files in the designated cache subdirectory
    final files = await storage.listAssetFiles(subDirectory);
    if (files.isEmpty) return 0;

    // Step 2: Calculate aggregate cache size and compare against maximum allowance
    var totalBytes = files.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    if (totalBytes <= policy.maxSizeBytes) {
      return 0; // Usage is within acceptable quota limits; no eviction needed
    }

    _logQuotaExceeded(totalBytes);

    // Step 3: Sort files ascending by last-modified timestamp (oldest / least recently used first)
    final sorted = List.of(files)..sort((a, b) => a.lastModified.compareTo(b.lastModified));

    var reclaimedBytes = 0;
    var evictedCount = 0;

    // Step 4: Iteratively evict oldest files until storage drops below target size threshold
    for (final file in sorted) {
      if (totalBytes <= policy.targetSizeBytes) {
        break; // Successfully reduced to target low-water mark
      }

      await storage.deleteAsset(file.relativePath);
      await dao.clearAssetPointer(relativePath: file.relativePath);

      totalBytes -= file.sizeBytes;
      reclaimedBytes += file.sizeBytes;
      evictedCount++;
    }

    _logPruneSuccess(evictedCount, reclaimedBytes, totalBytes);

    return reclaimedBytes;
  }

  // ===========================================================================
  // PRIVATE LOGGING HELPERS
  // ===========================================================================

  void _logQuotaExceeded(int totalBytes) {
    logger.warning(
      'Asset Storage',
      'Asset cache exceeded quota (${(totalBytes / 1024).toStringAsFixed(1)} KB > ${(policy.maxSizeBytes / 1024).toStringAsFixed(1)} KB). Pruning LRU files to ${(policy.targetSizeBytes / 1024).toStringAsFixed(1)} KB...',
      {'currentBytes': totalBytes, 'maxBytes': policy.maxSizeBytes},
    );
  }

  void _logPruneSuccess(int evictedCount, int reclaimedBytes, int remainingBytes) {
    logger.success(
      'Asset Storage',
      'LRU eviction complete: pruned $evictedCount files, reclaimed ${(reclaimedBytes / 1024).toStringAsFixed(1)} KB. New total: ${(remainingBytes / 1024).toStringAsFixed(1)} KB.',
      {'evictedCount': evictedCount, 'reclaimedBytes': reclaimedBytes, 'remainingBytes': remainingBytes},
    );
  }
}
