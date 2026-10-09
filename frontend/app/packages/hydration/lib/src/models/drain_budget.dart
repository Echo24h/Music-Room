/// Resource boundaries for background queue processing.
///
/// ### Why this exists (Concurrency in Flutter)
/// Dart code runs on a single event loop. If background processing runs uninterrupted,
/// it monopolizes the CPU microtask/event queue. Flutter needs the event loop every
/// ~16.6ms (at 60Hz) or ~8.3ms (at 120Hz) to compute layout, paint, and handle touch inputs.
///
/// This budget controls two critical limits:
/// 1. **Frame Jank Protection (During Foreground Use):**
///    Breaks down long-running work into small chunks. After each chunk, it pauses
///    for [frameYieldDuration] (typically 16ms), yielding control back to the Flutter
///    engine so upcoming UI frames can render without frame drops.
///
/// 2. **OS Deadline Compliance (During Background OS Tasks):**
///    Mobile operating systems terminate background execution aggressively:
///    - iOS `BGAppRefreshTask` permits ~30 seconds before killing the process.
///    - Android `WorkManager` imposes strict worker execution timeouts.
///    [timeLimit] sets an intentional stop threshold, allowing the loop to cleanly
///    commit SQLite transactions and shut down before the OS forcefully terminates it.
class HydrationDrainBudget {
  /// Maximum payload cost units permitted per batch query.
  ///
  /// Prevents:
  /// - Exceeding SQLite variable binding limits (e.g., SQLITE_MAX_VARIABLE_NUMBER).
  /// - Allocating massive JSON response payloads in memory.
  /// - Request timeouts on slow connections.
  final int maxCostPerBatch;

  /// Absolute deadline for a worker run.
  ///
  /// The worker checks `stopwatch.elapsed` after each batch. If elapsed time
  /// exceeds this threshold, the loop terminates immediately, persisting any
  /// completed work. Set to `null` when running indefinite background sync.
  final Duration? timeLimit;

  /// Yield pause inserted between consecutive database/network batches.
  ///
  /// Calling `await Future.delayed(frameYieldDuration)` gives the Dart event loop
  /// enough time to process pending gestures, animations, and render pipeline passes.
  /// Set to [Duration.zero] only when running in a headless background isolate
  /// or when the app is completely backgrounded where no UI needs to render.
  final Duration frameYieldDuration;

  const HydrationDrainBudget({
    this.maxCostPerBatch = 200,
    this.timeLimit,
    this.frameYieldDuration = const Duration(milliseconds: 16),
  });

  /// Preset tuned for foreground execution while the user is actively navigating.
  /// Prioritizes smooth 60/120fps UI by taking smaller batches and yielding regularly.
  const HydrationDrainBudget.foregroundInteractive()
      : maxCostPerBatch = 100,
        timeLimit = null,
        frameYieldDuration = const Duration(milliseconds: 16);

  /// Preset tuned for OS background tasks (WorkManager / BGAppRefreshTask).
  /// Maximizes throughput: yields 0ms (no UI active) and stops at 25 seconds
  /// to beat the OS 30-second watchdog crash.
  const HydrationDrainBudget.osBackgroundTask({Duration limit = const Duration(seconds: 25)})
      : maxCostPerBatch = 300,
        timeLimit = limit,
        frameYieldDuration = Duration.zero;
}