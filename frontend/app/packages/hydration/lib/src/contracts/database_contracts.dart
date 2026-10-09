import '../annotations/hydration_annotation.dart';
import 'assets_contracts.dart';

/// Representation of an in-flight or pending hydration task in the queue.
class HydrationQueueRecord {
  final String id;
  final String targetTable;
  final String recordId;
  final String fieldName;
  final PayloadWeight weight;
  final HydrationMode mode;
  final HydrationStatus status;
  final int retryCount;
  final int? nextRetryAt;
  final String? lastError;
  final String? remoteUrl;
  final int createdAt;

  const HydrationQueueRecord({
    required this.id,
    required this.targetTable,
    required this.recordId,
    required this.fieldName,
    this.weight = PayloadWeight.scalar,
    this.mode = HydrationMode.background,
    this.status = HydrationStatus.pending,
    this.retryCount = 0,
    this.nextRetryAt,
    this.lastError,
    this.remoteUrl,
    required this.createdAt,
  });
}

/// Abstract database abstraction for the Hydration library.
///
/// Decouples the hydration coordinator, JIT engine, worker, and asset managers
/// from concrete ORMs (such as Drift or SQLite). Any database engine implementing
/// this interface can be plugged into the hydration pipeline.
abstract interface class IHydrationDatabase implements IAssetHydrationDao {
  /// Returns the registered database schema fields for [table].
  List<DatabaseField> getTableFields(String table);

  /// Returns the list of all registered database table names.
  List<String> getAllRegisteredTables();

  /// Resolves a strongly-typed [DatabaseField] for [table] and [fieldName], or `null` if unknown.
  DatabaseField? resolveField(String table, String fieldName);

  /// Upserts a sparse patch dictionary for an entity identified by [id].
  Future<void> upsertSparsePatch<T extends DatabaseField>({
    required String id,
    required Map<T, dynamic> patch,
    HydrationStatus? status,
  });

  /// Checks if a record in [tableName] is marked as deleted/tombstoned.
  Future<bool> isRecordMarkedDeleted(String tableName, String id);

  /// Permanently deletes a record from [tableName].
  Future<int> deleteRecord(String tableName, String id);

  /// Purges all pending or in-progress hydration tasks targeting [tableName] for [id].
  Future<int> purgeHydrationTasks(String tableName, String id);

  /// Returns the number of queue tasks currently in [HydrationStatus.pending] state.
  Future<int> getPendingQueueCount();

  /// Retrieves a batch of pending hydration queue tasks ready for processing.
  Future<List<HydrationQueueRecord>> fetchPendingQueueBatch({
    required int limit,
    int? currentTimestamp,
  });

  /// Retrieves tasks currently pending or processing in the queue.
  Future<List<HydrationQueueRecord>> fetchInFlightQueueTasks();

  /// Resets interrupted in-flight tasks (`inProgress`) back to `pending`.
  Future<int> resetInterruptedQueueTasks();

  /// Updates status, retry count, and error metadata for specific queue items.
  Future<void> updateQueueItemStatus({
    required String itemId,
    required HydrationStatus status,
    int? retryCount,
    int? nextRetryAt,
    String? lastError,
  });

  /// Bulk updates the status of multiple queue tasks by [itemIds].
  Future<void> updateQueueStatus({
    required List<String> itemIds,
    required HydrationStatus status,
  });

  /// Permanently deletes resolved queue tasks by [itemIds].
  Future<void> deleteQueueItems(List<String> itemIds);

  /// Enqueues a new hydration task into the persistent queue.
  Future<void> enqueueTask({
    required String targetTable,
    required String recordId,
    required String fieldName,
    PayloadWeight weight = PayloadWeight.scalar,
    HydrationMode mode = HydrationMode.background,
    HydrationStatus status = HydrationStatus.pending,
    String? remoteUrl,
  });

  /// Reads sparse column values for an entity [id] in [tableName].
  Future<Map<String, dynamic>?> fetchSparseRow({
    required String tableName,
    required String id,
    required Iterable<String> columns,
  });

  /// Returns row IDs for records in [tableName] where `hydration_status` is [HydrationStatus.pending].
  Future<List<String>> fetchPendingRecordIds({
    required String tableName,
    required int limit,
  });

  /// Bulk updates `hydration_status` for a specific list of record [ids] in [tableName].
  Future<int> bulkUpdateHydrationStatus({
    required String tableName,
    required List<String> ids,
    required HydrationStatus status,
  });

  /// Fetches all record IDs present in [tableName].
  Future<List<String>> fetchAllRowIds({
    required String tableName,
  });

  /// Checks which IDs in [candidateIds] currently exist in [tableName].
  Future<Set<String>> fetchExistingMatchingIds({
    required String tableName,
    required List<String> candidateIds,
  });

  /// Executes [action] inside an atomic database transaction.
  Future<T> transaction<T>(Future<T> Function() action);

  /// Closes database connection resources.
  Future<void> close();
}
