import 'dart:async';
import 'package:chihuahua/chihuahua.dart';

import '../../contracts/_contracts.dart';
import 'hydration_idle_coordinator.dart';

/// Binds background hydration processing to the Chihuahua client lifecycle.
///
/// Reactively triggers a queue drain upon reconnecting ([ChihuahuaState.connected])
/// and halts active background work when connectivity drops ([ChihuahuaState.disconnected]).
class ChihuahuaHydrationBinder {
  final ChihuahuaClient chihuahuaClient;
  final IHydrationDrainWorker worker;
  final HydrationIdleCoordinator? idleCoordinator;

  StreamSubscription<ChihuahuaState>? _stateSub;
  bool _isDisposed = false;

  ChihuahuaHydrationBinder({
    required this.chihuahuaClient,
    required this.worker,
    this.idleCoordinator,
    bool autoStart = true,
  }) {
    if (autoStart) {
      start();
    }
  }

  // ===========================================================================
  // CONNECTION SUBSCRIPTION LIFECYCLE
  // ===========================================================================

  /// Begins listening to Chihuahua state changes.
  void start() {
    if (_isDisposed) return;

    // Step 1: Cancel any existing subscription
    _stateSub?.cancel();

    // Step 2: Subscribe to connection state stream from Chihuahua client
    _stateSub = chihuahuaClient.onStateChanged.listen(_handleStateChanged);

    // Step 3: If client is already connected at binding time, trigger initial drain pass
    if (chihuahuaClient.connectionState == ChihuahuaState.connected) {
      _triggerDrain();
    }
  }

  // ===========================================================================
  // STATE CHANGE EVENT HANDLING
  // ===========================================================================

  /// Evaluates connection status transitions and drives worker execution.
  void _handleStateChanged(ChihuahuaState state) {
    if (_isDisposed) return;

    switch (state) {
      case ChihuahuaState.connected:
        // Connected: trigger reactive drain pass to catch up on pending queue tasks
        _triggerDrain();
        break;
      case ChihuahuaState.disconnected:
      case ChihuahuaState.authRequired:
        // Disconnected or unauthorized: halt worker to avoid futile network errors
        worker.cancel();
        break;
      case ChihuahuaState.connecting:
      case ChihuahuaState.authenticating:
      case ChihuahuaState.catchingUp:
      case ChihuahuaState.reconnecting:
        // Client in transition; allow current batch to finish or yield
        break;
    }
  }

  /// Dispatches an asynchronous queue drain pass without blocking the listener.
  void _triggerDrain() {
    unawaited(worker.processPendingQueue());
  }

  // ===========================================================================
  // RESOURCE DISPOSAL
  // ===========================================================================

  /// Cancels listeners and releases subscription resources.
  void dispose() {
    _isDisposed = true;
    _stateSub?.cancel();
    _stateSub = null;
  }
}
