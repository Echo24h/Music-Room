import '../models/drain_budget.dart';

// ============================================================================
// ARCHITECTURAL OVERVIEW: BACKGROUND DRAIN & RUNTIME BUDGETING
// ============================================================================
//
// In an offline-first architecture, entities initially enter the local SQLite
// database in a "sparse" or baseline state. Only critical identifier fields, 
// titles, or foreign keys are saved immediately, leaving heavy or secondary 
// columns (e.g., full biographies, analytics metrics, audio waveforms, or 
// album art BLOBs) unpopulated.
//
// While the user is navigating the app, the foreground interface demands low 
// latency and 60/120 FPS rendering. Background hydration exists to backfill 
// these sparse fields silently so data is available before the user explicitly 
// requests it, without saturating the cellular radio, locking SQLite threads, 
// or triggering UI frame drops (jank).
//
// Background processing occurs across three operational contexts:
// 1. Idle Foreground Periods: When the user is dwelling on a static screen and
//    the main thread has minimal GPU/CPU load.
// 2. Application Inactive / Backgrounded Lifecycles: Short execution windows 
//    granted by the OS when the user moves the application out of view.
// 3. Headless OS Tasks: Periodic background tasks triggered via native workers 
//    (Android WorkManager, iOS BGAppRefreshTask) during device charging/Wi-Fi.
//
// The HydrationDrainBudget balances this work across two distinct dimensions:
//
// - Per-Request Payload Cost Accumulator:
//   Fields are assigned a discrete PayloadWeight (scalar = 1 unit, composite = 4
//   units, heavyBlob = 20 units). Rather than slicing fixed row counts (e.g., 
//   LIMIT 100), the worker uses a knapsack accumulator. It adds pending rows 
//   to a single HTTP patch request until the total cost units reach 
//   maxCostPerBatch. This prevents bundling 100 high-resolution images into 
//   a single request (which would trigger OOM crashes or socket timeouts) while 
//   still allowing up to 200 lightweight integer/string fields per request.
//
// - Single-Threaded Event Loop Yielding & OS Watchdogs:
//   Dart code runs on a single event loop. An uninterrupted while-loop doing 
//   heavy SQLite batch writes and JSON decoding will starve Flutter's engine, 
//   causing frame drops. The budget injects a frameYieldDuration (typically 16ms)
//   between batches, giving Flutter time to process gesture events and frame 
//   rasterization. When running under native OS workers, timeLimit enforces an 
//   intentional cutoff (e.g., 25s on iOS) so the loop can cleanly commit in-flight
//   work and exit before the OS watchdog abruptly kills the process.
// ============================================================================

/// Contract for asynchronously draining the SQLite `hydration_queue`.
///
/// Processes rows marked `status = pending` ordered by `mode ASC, weight DESC, id ASC`.
/// Invoked by headless OS tasks (WorkManager), lifecycle pause handlers,
/// or post-frame idle callbacks.
abstract interface class IHydrationDrainWorker {
  /// Whether the drain loop is actively querying, fetching, or committing batches.
  bool get isRunning;

  /// Executes sequential batch processing according to [budget].
  ///
  /// Returns the total number of records successfully hydrated during the invocation.
  Future<int> processPendingQueue({
    HydrationDrainBudget budget = const HydrationDrainBudget(),
  });

  /// Signals the running worker loop to halt immediately after completing its
  /// current in-flight batch transaction.
  void cancel();
}