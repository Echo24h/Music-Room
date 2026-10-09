import 'dart:async';
import 'package:flutter/foundation.dart';

import '../contracts/_contracts.dart';

/// Contract for hydration gate bypass.
abstract interface class IHydrationGate {
  ValueListenable<bool> get isDrainedListenable;
  bool get isDrained;
  Future<void> initialize();
  bool isRecordHydrated(String table, String id);
  void markRecordHydrated(String table, String id);
  void markFullyDrained();
  void invalidate();
  void dispose();
}

/// Concrete implementation of [IHydrationGate].
class HydrationGate implements IHydrationGate {
  final IHydrationDatabase _db;
  final ValueNotifier<bool> _isDrainedNotifier;

  /// Fast-lookup set for records hydrated in the current session.
  /// Keys are stored as "$table:$id".
  /// Cleared automatically once [_isDrainedNotifier.value] is true to free memory.
  final Set<String> _hydratedRecords = <String>{};

  HydrationGate(this._db, {bool initialDrained = false})
      : _isDrainedNotifier = ValueNotifier<bool>(initialDrained);

  @override
  ValueListenable<bool> get isDrainedListenable => _isDrainedNotifier;

  @override
  bool get isDrained => _isDrainedNotifier.value;

  /// Initializes the gate state by querying whether any pending items remain
  /// in the SQLite hydration queue.
  ///
  /// Should be called during app boot or database initialization.
  @override
  Future<void> initialize() async {
    final pendingCount = await _db.getPendingQueueCount();
    final drained = pendingCount == 0;
    _isDrainedNotifier.value = drained;
    if (drained) {
      _hydratedRecords.clear();
    }
  }

  @override
  bool isRecordHydrated(String table, String id) {
    if (_isDrainedNotifier.value) return true;
    return _hydratedRecords.contains(_formatKey(table, id));
  }

  @override
  void markRecordHydrated(String table, String id) {
    if (_isDrainedNotifier.value) return;
    _hydratedRecords.add(_formatKey(table, id));
  }

  @override
  void markFullyDrained() {
    if (_isDrainedNotifier.value) return;
    _isDrainedNotifier.value = true;
    _hydratedRecords.clear();
  }

  @override
  void invalidate() {
    _hydratedRecords.clear();
    if (_isDrainedNotifier.value) {
      _isDrainedNotifier.value = false;
    }
  }

  /// Releases resources bound to the notifier.
  @override
  void dispose() {
    _isDrainedNotifier.dispose();
    _hydratedRecords.clear();
  }

  static String _formatKey(String table, String id) => '$table:$id';
}