import 'package:flutter/widgets.dart';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Observes Flutter application lifecycle state transitions (pause, resume)
/// to intelligently coordinate background hydration work.
///
/// * When the app moves to the background (paused), launches a drain pass with
///   zero frame yielding since UI rendering is suspended.
/// * When the app returns to the foreground (resumed), cancels any running background
///   work immediately to avoid stealing CPU and battery from interactive UI rendering.
class HydrationLifecycleObserver {
  final IHydrationDrainWorker _worker;
  final IHydrationGate _gate;
  late final AppLifecycleListener _listener;

  HydrationLifecycleObserver(this._worker, this._gate) {
    _listener = AppLifecycleListener(
      onPause: _onAppPaused,
      onResume: _onAppResumed,
    );
  }

  // ===========================================================================
  // APPLICATION LIFECYCLE EVENT HANDLERS
  // ===========================================================================

  /// Invoked when the application transitions into the background.
  void _onAppPaused() {
    // Step 1: Check if the hydration gate is already drained
    if (_gate.isDrained) return;

    // Step 2: Dispatch drain with zero frame yields because the UI is no longer rendering
    _worker.processPendingQueue(
      budget: const HydrationDrainBudget(
        maxCostPerBatch: 200,
        timeLimit: Duration(seconds: 8),
        frameYieldDuration: Duration.zero,
      ),
    );
  }

  /// Invoked when the application returns to the foreground.
  void _onAppResumed() {
    // Step 1: If a background pass is still active, cancel it immediately
    // to give 100% thread/frame priority back to the interactive user interface
    _worker.cancel();
  }

  // ===========================================================================
  // RESOURCE DISPOSAL
  // ===========================================================================

  /// Releases the underlying [AppLifecycleListener] subscription.
  void dispose() => _listener.dispose();
}