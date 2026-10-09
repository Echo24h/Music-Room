// lib/core/hydration/src/models/asset_quota_policy.dart

/// Configuration defining limits and eviction thresholds for local binary asset storage.
class AssetQuotaPolicy {
  /// Maximum permitted storage size in bytes before eviction is triggered.
  /// Default: 250 MB.
  final int maxSizeBytes;

  /// Target storage size in bytes that the pruner attempts to reach during eviction.
  /// Default: 200 MB.
  final int targetSizeBytes;

  /// Throttle window to avoid excessive filesystem modification timestamp updates.
  final Duration touchThrottle;

  const AssetQuotaPolicy({
    this.maxSizeBytes = 250 * 1024 * 1024,
    this.targetSizeBytes = 200 * 1024 * 1024,
    this.touchThrottle = const Duration(minutes: 5),
  });

  /// Factory for unit tests or constrained environments with small byte limits.
  const AssetQuotaPolicy.constrained({
    required this.maxSizeBytes,
    required this.targetSizeBytes,
    this.touchThrottle = Duration.zero,
  });
}
