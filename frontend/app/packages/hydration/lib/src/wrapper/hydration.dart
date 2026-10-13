import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import '../annotations/hydration_annotation.dart';
import '../contracts/_contracts.dart';
import '../models/hydration.models.dart';
import '../core/snapshot/snapshot_manager.dart';
import '../core/foreground/hydration_engine_jit.dart';
import '../core/background/drain_worker.dart';
import '../core/background/chihuahua_connection_binder.dart';
import '../core/background/hydration_idle_coordinator.dart';
import '../core/assets/asset_router.dart';
import '../core/assets/asset_download.dart';
import '../core/assets/asset_download.db.dart';
import '../core/assets/asset_download.filesystem.dart';
import '../core/assets/asset_event_listener.dart';
import '../core/assets/asset_lru_pruner.dart';
import '../core/assets/asset_orphan_cleaner.dart';
import '../hydration_engine.dart';

// =============================================================================
// SCENARIO A: APP STARTUP & COLD BOOT INITIALIZATION
// =============================================================================

/// Encapsulates application startup, baseline snapshot installation, SQLite gate
/// boot, and crash recovery routines.
///
/// Use this context during initial application bootstrapping in `main()` or splash screens.
class HydrationBootstrap {
  final HydrationSnapshotManager snapshotManager;
  final HydrationGate gate;

  HydrationBootstrap({
    required this.snapshotManager,
    required this.gate,
  });

  /// Installs a pre-packaged or server-provided baseline snapshot archive (v[snapshotVersion])
  /// directly into SQLite, bypassing the need to fetch thousands of historical patches individually.
  Future<void> installBaseline({
    required int snapshotVersion,
    required String archivePath,
  }) =>
      snapshotManager.installBaselineSnapshot(
        snapshotVersion: snapshotVersion,
        archivePath: archivePath,
      );

  /// Queries the local metadata store to determine the version of the currently applied
  /// baseline snapshot, or `null` if no snapshot has been installed.
  Future<int?> getInstalledVersion() =>
      snapshotManager.getInstalledSnapshotVersion();

  /// Scans the persistent SQLite queue and recovers any tasks left in an `inProgress`
  /// state due to an unexpected process termination, crash, or OS kill.
  Future<void> recoverInterruptedTasks() =>
      snapshotManager.recoverInterruptedTasks();

  /// Queries SQLite to check if pending hydration queue records remain from previous sessions,
  /// updating the internal gate state (`isDrained`) accordingly.
  Future<void> initializeGate() => gate.initialize();

  /// Handles server-side snapshot fallback events signaled when the Chihuahua catchup log
  /// is truncated or expired.
  Future<Int64> handleServerSnapshotFallback({
    required List<String> aggregateIds,
    required bool isFullReset,
    String? table,
    IAssetDownloadCoordinator? coordinatorOverride,
  }) =>
      snapshotManager.handleServerSnapshotFallback(
        aggregateIds: aggregateIds,
        isFullReset: isFullReset,
        table: table,
        coordinatorOverride: coordinatorOverride,
      );
}

// =============================================================================
// SCENARIO B: UI DISPLAY & ASSET PRESENTATION
// =============================================================================

/// Encapsulates media/image URL resolution, local LRU cache freshness tracking,
/// and synchronous or viewport Just-In-Time (JIT) hydration requests.
///
/// Use this context from Flutter widgets and presentation views.
class HydrationMedia {
  final AssetRouter router;
  final IAssetStorageRepository storage;
  final HydrationEngine engine;
  final JitHydrationEngine jitEngine;
  final IAssetDownloadCoordinator? assetCoordinator;

  HydrationMedia({
    required this.router,
    required this.storage,
    required this.engine,
    required this.jitEngine,
    this.assetCoordinator,
  });

  /// Downloads [remoteUrl] to local storage and commits the resulting relative
  /// path into the record's `<column>_local_path` column. Concurrent calls for
  /// the same asset are deduplicated by the coordinator.
  Future<void> hydrateAsset({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String remoteUrl,
    String? subDirectory,
  }) async {
    final coordinator = assetCoordinator;
    if (coordinator == null) return;
    await coordinator.hydrateAsset(
      table: table,
      recordId: recordId,
      field: field,
      remoteUrl: remoteUrl,
      subDirectory: subDirectory ?? HttpHeaderConstants.defaultSubDir,
    );
  }

  /// Generates a fully-resolved [Uri] for an image on the backend middleware gateway.
  Uri buildImageUrl({
    required String table,
    required String recordId,
    required DatabaseField field,
    String extension = 'png',
  }) =>
      router.buildImageUrl(
        table: table,
        recordId: recordId,
        field: field,
        extension: extension,
      );

  /// Updates the filesystem last-modified access timestamp of a cached asset to prevent
  /// premature eviction by the LRU cache pruner.
  Future<void> touchAsset(String relativePath) => storage.touchAsset(relativePath);

  /// Checks whether [requiredFields] are already present in local SQLite.
  /// If any fields are NULL, synchronously fetches sparse patches and persists them.
  Future<void> hydrateIfMissing<T extends DatabaseField>({
    required String id,
    required Set<T> requiredFields,
  }) =>
      engine.hydrateIfMissing(id: id, requiredFields: requiredFields);

  /// Submits a high-frequency Just-In-Time (JIT) hydration request for an entity entering
  /// the active viewport, applying starvation-free debouncing.
  void requestJit({
    required String table,
    required String id,
    Set<DatabaseField>? fields,
    bool immediate = false,
  }) =>
      jitEngine.request(
        table: table,
        id: id,
        fields: fields,
        immediate: immediate,
      );
}

// =============================================================================
// SCENARIO C: BACKGROUND STORAGE MAINTENANCE & CONNECTIVITY
// =============================================================================

/// Encapsulates periodic storage cleanup, cache quota enforcement, orphan asset deletion,
/// and background queue drain operations.
///
/// Use this context during scheduled maintenance, low-disk warnings, or network reconnects.
class HydrationMaintenance {
  final HydrationDrainWorker worker;
  final AssetLruCachePruner? pruner;
  final AssetOrphanCleaner? orphanCleaner;

  HydrationMaintenance({
    required this.worker,
    this.pruner,
    this.orphanCleaner,
  });

  /// Runs complete maintenance over local binary storage: prunes excess files above quota
  /// and deletes orphan files whose database rows no longer exist.
  Future<int> runStorageMaintenance({
    String subDirectory = HttpHeaderConstants.defaultSubDir,
  }) =>
      worker.runStorageMaintenance(subDirectory: subDirectory);

  /// Enforces cache disk quota by deleting oldest accessed assets until disk usage falls below policy quota.
  Future<int> pruneCacheToQuota({
    String subDirectory = HttpHeaderConstants.defaultSubDir,
  }) async {
    if (pruner == null) return 0;
    return await pruner!.pruneToQuota(subDirectory: subDirectory);
  }

  /// Scans the asset directory and deletes cached files that are no longer referenced by active SQLite records.
  Future<int> cleanOrphanAssets({
    String subDirectory = HttpHeaderConstants.defaultSubDir,
  }) async {
    if (orphanCleaner == null) return 0;
    return await orphanCleaner!.cleanOrphans(subDirectory: subDirectory);
  }

  /// Triggers an immediate background sweep pass to drain pending offline patches from SQLite.
  Future<void> syncNow({int batchSize = 50}) =>
      worker.runBackgroundSweep(batchSize: batchSize);

  /// Drains eligible pending queue items up to the specified [budget] constraint.
  Future<int> processPendingQueue({
    HydrationDrainBudget budget = const HydrationDrainBudget(),
  }) =>
      worker.processPendingQueue(budget: budget);
}

// =============================================================================
// SCENARIO D: APP TEARDOWN, LOGOUT & STATE PRESERVATION
// =============================================================================

/// Encapsulates application lifecycle hooks, saving in-flight progress on app pause,
/// tracking user idle status, and resource teardown on logout.
///
/// Use this context during app suspension, user logout, or widget unmounting.
class HydrationLifecycle {
  final HydrationSnapshotManager snapshotManager;
  final HydrationDrainWorker worker;
  final ChihuahuaHydrationBinder binder;
  final HydrationGate gate;
  final HydrationIdleCoordinator? idleCoordinator;

  HydrationLifecycle({
    required this.snapshotManager,
    required this.worker,
    required this.binder,
    required this.gate,
    this.idleCoordinator,
  });

  /// Flushes current in-flight queue and snapshot status to disk when the app enters background or pauses.
  Future<void> persistInFlightState() =>
      snapshotManager.persistInFlightState();

  /// Reports user UI activity (e.g. touch or scroll gesture), deferring heavy sync tasks while active.
  void reportActivity() => idleCoordinator?.reportActivity();

  /// Halts the background worker polling timer and cancels any in-progress batch iterations.
  void stopWorker() => worker.stop();

  /// Completely disposes all background listeners, binders, and gate resources upon user logout or app exit.
  void dispose() {
    worker.stop();
    binder.dispose();
    gate.dispose();
    idleCoordinator?.dispose();
  }
}

// =============================================================================
// SCENARIO E: FAST-PATH HYDRATION BYPASS & STATE
// =============================================================================

/// Encapsulates fast-path in-memory bypass checks, gate invalidation, and queue drained status observation.
///
/// Use this context to avoid unnecessary SQLite and network roundtrips for entities already hydrated.
class HydrationFastPath {
  final HydrationGate gate;

  HydrationFastPath(this.gate);

  /// Checks whether [recordId] in [table] has already been hydrated in this session or if the entire queue is drained.
  bool isRecordHydrated({required String table, required String id}) =>
      gate.isRecordHydrated(table, id);

  /// Manually marks a record as hydrated in the fast-path memory set.
  void markRecordHydrated({required String table, required String id}) =>
      gate.markRecordHydrated(table, id);

  /// Marks the entire SQLite queue as drained, short-circuiting all subsequent gate checks.
  void markFullyDrained() => gate.markFullyDrained();

  /// Returns `true` if the hydration queue has been completely drained.
  bool get isDrained => gate.isDrained;

  /// A reactive listenable notifier tracking whether the database queue is fully drained.
  ValueListenable<bool> get isDrainedListenable => gate.isDrainedListenable;

  /// Invalidates the gate cache and re-enables queue checking (e.g. after schema migrations or full data resets).
  void invalidate() => gate.invalidate();
}

// =============================================================================
// PUBLIC WRAPPER: HYDRATION
// =============================================================================

/// The unified top-level facade for the entire hydration subsystem.
///
/// This wrapper encapsulates the five primary operational contexts:
/// * [bootstrap]: Cold start seeding, snapshot recovery, and gate initialization.
/// * [media]: Image URL building, LRU asset access, and on-demand UI hydration.
/// * [maintenance]: Background queue sweeps, cache quota pruning, and orphan cleaning.
/// * [lifecycle]: App suspension persistence, user idle coordination, and resource disposal.
/// * [fastPath]: In-memory hydration fast-path bypass checks and status listenables.
///
/// **Design Guarantee**:
/// This class is designed to be the **only** hydration instance provided in the
/// context of the Flutter app. Frontend code interacts strictly with this facade or
/// its dedicated context wrappers.
class Hydration {
  final HydrationBootstrap bootstrap;
  final HydrationMedia media;
  final HydrationMaintenance maintenance;
  final HydrationLifecycle lifecycle;
  final HydrationFastPath fastPath;

  static ScreenHydrationRegistry? _registry;

  /// Registers the statically generated route-to-fields hydration registry.
  static void setRegistry(ScreenHydrationRegistry registry) {
    _registry = registry;
  }

  /// Returns immediate required database fields for a given route widget type.
  static Set<DatabaseField> fieldsForRoute(Type routeType) {
    return _registry?.routeImmediateFields[routeType] ?? const {};
  }

  Hydration({
    required this.bootstrap,
    required this.media,
    required this.maintenance,
    required this.lifecycle,
    required this.fastPath,
  });

  /// Factory constructor that initializes all internal hydration engines, workers,
  /// download coordinators, routers, and binders with production defaults.
  factory Hydration.configure({
    required IHydrationDatabase db,
    required ChihuahuaClient chihuahuaClient,
    required PatchApiClient patchClient,
    required Uri middlewareUri,
    Directory? assetStorageDir,
    int maxConcurrentDownloads = 3,
    HydrationLogger? logger,
  }) {
    final effectiveLogger = logger ?? HydrationLogger.shared;
    ChihuahuaAssetEventParser.defaultFieldResolver ??= db.resolveField;

    // 1. Core Engines
    final hydrationEngine = HydrationEngine(db, patchClient);
    final jitEngine = JitHydrationEngine(db, patchClient, logger: effectiveLogger);
    final worker = BackgroundSyncWorker(db, patchClient)..start();
    final connectionBinder = ChihuahuaHydrationBinder(
      chihuahuaClient: chihuahuaClient,
      worker: worker,
    );

    // 2. Asset Subsystem
    final assetRouter = AssetRouter.fromMiddlewareUri(middlewareUri);
    final storageDir = assetStorageDir ??
        Directory.systemTemp.createTempSync('patches_assets_');
    final assetStorage = LocalAssetStorageRepository(storageDir);
    final assetCoordinator = AssetDownloadCoordinator(
      dao: AssetHydrationDao(db),
      storage: assetStorage,
      router: assetRouter,
      maxConcurrentDownloads: maxConcurrentDownloads,
      logger: effectiveLogger,
    );
    final assetListener = AssetEventListener(
      downloadCoordinator: assetCoordinator,
      db: db,
    );
    assetListener.startListening(chihuahuaClient.commandContext.eventBus.globalEvents);

    // 3. Maintenance Helpers
    final dao = AssetHydrationDao(db);
    final pruner = AssetLruCachePruner(storage: assetStorage, dao: dao);
    final orphanCleaner = AssetOrphanCleaner(storage: assetStorage, dao: dao);

    // 4. Snapshot Manager
    final snapshotManager = HydrationSnapshotManager(
      db: db,
      chihuahuaClient: chihuahuaClient,
      patchClient: patchClient,
      assetCoordinator: assetCoordinator,
      orphanCleaner: orphanCleaner,
      logger: effectiveLogger,
    );

    // 5. Gate & Idle Coordinator
    final gate = HydrationGate(db);
    final idleCoordinator = HydrationIdleCoordinator(worker, gate);

    // 6. Build Contexts
    final bootstrap = HydrationBootstrap(
      snapshotManager: snapshotManager,
      gate: gate,
    );
    final media = HydrationMedia(
      router: assetRouter,
      storage: assetStorage,
      engine: hydrationEngine,
      jitEngine: jitEngine,
      assetCoordinator: assetCoordinator,
    );
    final maintenance = HydrationMaintenance(
      worker: worker,
      pruner: pruner,
      orphanCleaner: orphanCleaner,
    );
    final lifecycle = HydrationLifecycle(
      snapshotManager: snapshotManager,
      worker: worker,
      binder: connectionBinder,
      gate: gate,
      idleCoordinator: idleCoordinator,
    );
    final fastPath = HydrationFastPath(gate);

    return Hydration(
      bootstrap: bootstrap,
      media: media,
      maintenance: maintenance,
      lifecycle: lifecycle,
      fastPath: fastPath,
    );
  }

  // ===========================================================================
  // CONVENIENCE SHORTCUTS
  // ===========================================================================

  /// Shortcut for [media.hydrateIfMissing].
  Future<void> hydrateIfMissing<T extends DatabaseField>({
    required String id,
    required Set<T> requiredFields,
  }) =>
      media.hydrateIfMissing(id: id, requiredFields: requiredFields);

  /// Shortcut for [media.buildImageUrl].
  Uri buildImageUrl({
    required String table,
    required String recordId,
    required DatabaseField field,
    String extension = 'png',
  }) =>
      media.buildImageUrl(
        table: table,
        recordId: recordId,
        field: field,
        extension: extension,
      );

  /// Shortcut for [maintenance.syncNow].
  Future<void> syncNow({int batchSize = 50}) =>
      maintenance.syncNow(batchSize: batchSize);

  /// Shortcut for [lifecycle.dispose].
  void dispose() => lifecycle.dispose();
}
