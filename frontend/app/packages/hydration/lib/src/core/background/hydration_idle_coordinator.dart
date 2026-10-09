import 'dart:async';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Coordinates opportunistic background hydration during periods of user inactivity.
///
/// Listens to UI interaction signals (via [reportActivity]):
/// * If user interacts, cancels any running background work immediately.
/// * After 4 seconds of continuous user inactivity, arms a foreground interactive
///   drain pass with frame-yielding enabled to prevent dropping frames.
class HydrationIdleCoordinator {
  final IHydrationDrainWorker _worker;
  final IHydrationGate _gate;
  Timer? _idleTimer;

  HydrationIdleCoordinator(this._worker, this._gate);

  // ===========================================================================
  // USER ACTIVITY & IDLE SCHEDULING
  // ===========================================================================

  /// Signals that the user performed an interaction (touch, scroll, tap).
  ///
  /// Resets the idle countdown and interrupts active background tasks.
  void reportActivity() {
    // Step 1: Cancel any previously scheduled idle timer
    _idleTimer?.cancel();

    // Step 2: If background work is actively running, cancel it to free CPU for the user
    if (_worker.isRunning) {
      _worker.cancel();
    }

    // Step 3: Check if all hydration work is already completed
    if (_gate.isDrained) return;

    // Step 4: Schedule an idle drain pass after 4 seconds of stillness
    _idleTimer = Timer(const Duration(seconds: 4), () {
      _worker.processPendingQueue(
        budget: const HydrationDrainBudget.foregroundInteractive(),
      );
    });
  }

  // ===========================================================================
  // RESOURCE DISPOSAL
  // ===========================================================================

  /// Cancels timers and stops any ongoing worker tasks.
  void dispose() {
    _idleTimer?.cancel();
    _worker.cancel();
  }
}