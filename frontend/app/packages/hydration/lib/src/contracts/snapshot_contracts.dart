// ============================================================================
// ARCHITECTURAL OVERVIEW: RECOVERY SNAPSHOTS & COLD RESYNCHRONIZATION
// ============================================================================
//
// Offline-first applications rely on local queues and delta changes (missed 
// commands, append-only operation logs, or incremental timestamp queries) to 
// reconcile state when network connectivity returns.
//
// However, incremental deltas fail under two specific conditions:
// 1. Extended Offline Durations (Compaction Horizon):
//    If a client remains offline longer than the server's change-retention 
//    cutoff (e.g., 30 days of tombstoned records or pruned transaction logs), 
//    the delta stream is broken. Attempting to catch up by replaying thousands 
//    of missed mutations is slow, prone to merge conflicts, and exhausts memory.
// 2. Cold Initial Onboarding:
//    A fresh installation cannot realistically queue 50,000 granular field 
//    patches over individual HTTP round-trips.
//
// In both scenarios, the system executes a Snapshot Reset:
// - Baseline Snapshot Ingestion:
//   The client downloads a pre-compacted baseline archive (a compressed raw 
//   SQLite file or unified data dump). It installs this baseline directly, 
//   bringing the client up to a known checkpoint version in a single step.
// - Resolving Pending Offline Updates:
//   If the user generated local edits while offline during this extended window, 
//   the baseline snapshot establishes the new canonical baseline *first*. 
//   Local pending mutations are then rebased on top of this freshly established 
//   state, preventing stale state overwrites.
//
// Why Snapshots Are a Special Case of Hydration:
// Snapshot restoration shares the identical underlying contract as field 
// hydration: its primary job is moving sparse or stale SQLite records into 
// a completed state.
// 
// While normal hydration fetches sparse column patches via the patch endpoint 
// using granular record IDs (`/patches?table=songs&ids=1,2,3`), the snapshot 
// workflow invokes the same patch infrastructure using a version boundary 
// (`/patches/snapshot?since_version=X`). It treats the entire local database 
// as an unhydrated collection, bulk-updating sparse values in a single high-throughput 
// write transaction, resetting interrupted `inProgress` queue rows, and marking 
// `all_fields_hydrated = 1` once completed.
// ============================================================================

/// Tracks the baseline dataset checkpoint and queue persistence checkpoints.
abstract interface class IHydrationSnapshotManager {
  /// Returns the latest local snapshot version or timestamp.
  Future<int?> getInstalledSnapshotVersion();

  /// Applies a full baseline snapshot archive (e.g., pre-seeded SQLite file or bulk JSON seed).
  ///
  /// Bypasses the hydration queue entirely and marks seeded fields as done.
  Future<void> installBaselineSnapshot({
    required int snapshotVersion,
    required String archivePath,
  });

  /// Captures an in-memory recovery snapshot of pending/in-flight IDs to disk
  /// before the OS process terminates.
  Future<void> persistInFlightState();

  /// Restores interrupted in-progress requests back to pending status after app restart.
  Future<void> recoverInterruptedTasks();
}