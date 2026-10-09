import 'dart:async';
import '../models/hydration.models.dart';
import 'background_contracts.dart';
import 'foreground_contracts.dart';
import 'snapshot_contracts.dart';

export 'background_contracts.dart';
export 'foreground_contracts.dart';
export 'snapshot_contracts.dart';
export 'assets_contracts.dart';
export 'logging_contracts.dart';
export 'database_contracts.dart';

/// Predicate determining whether an entity is currently pending deletion (e.g. in Outbox or CRDT soft tombstone).
typedef DeletionPredicate = FutureOr<bool> Function(String table, String id);

// TODO: Change the json to protobuf type
abstract interface class PatchApiClient {
  /// Fetches sparse column patches for records within a target table.
  ///
  /// Supports [ids] paired with [fieldMask], or [requests] mapping
  /// record primary keys to the column identifiers that need hydration.
  Future<List<Map<String, dynamic>>> fetchPatch({
    required String table,
    List<String>? ids,
    Set<String>? fieldMask,
    Map<String, Set<String>>? requests,
  });
}

/// Top-level coordinator for the entire database hydration pipeline.
///
/// Unifies the [gate], [jit] engine, and background [worker] behind a single API.
/// Application code and dependency injection trees interact primarily with this interface.
abstract interface class IHydrationEngine {
  /// The bypass gate controlling fast-path short-circuiting.
  HydrationGate get gate;

  /// Viewport JIT debouncer for list scrolling and inline widgets.
  IJitHydrationEngine get jit;

  /// Background batch runner for persistent SQLite queue draining.
  IHydrationDrainWorker get worker;

  /// Manager to handle snapshots.
  IHydrationSnapshotManager get snapshots;

  /// Boots the hydration subsystem.
  ///
  /// Checks persistent SQLite metadata to determine whether previous sessions
  /// already completed hydration, setting [IHydrationGate.isDrained] accordingly.
  Future<void> initialize();

  /// Fast viewport trigger. Delegates directly to [IJitHydrationEngine.request]
  /// if [IHydrationGate.isDrained] is false.
  void requestJit({required String table, required String id});

  /// Route mount trigger. Resolves pre-aggregated fields from the generated
  /// `ScreenHydrationRegistry` and dispatches immediate bulk fetching.
  void requestScreenMount({required Type screenType, required String entityId});

  /// Triggers a queue drain pass using [worker] within the given [timeBudget].
  Future<void> drainQueue({Duration? timeBudget});

  /// Invalidate all caches and SQLite flags following a schema update or migration.
  Future<void> invalidate();
}