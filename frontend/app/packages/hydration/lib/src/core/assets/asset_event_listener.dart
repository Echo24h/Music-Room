import 'dart:async';

import 'package:chihuahua/chihuahua.dart';
import '../../annotations/hydration_annotation.dart';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';

/// Callback definition invoked whenever an asset update event is received.
typedef OnAssetUpdateCallback = Future<void> Function(
  AssetUpdateNotification notification,
);

/// Function resolving strongly-typed [DatabaseField] metadata.
typedef DatabaseFieldResolver = DatabaseField? Function(String table, String fieldName);

// =============================================================================
// SERVER EVENT PARSER
// =============================================================================

/// Default parser translating Chihuahua [ServerEvent] notifications into [AssetUpdateNotification].
class ChihuahuaAssetEventParser implements IAssetEventParser<ServerEvent> {
  static DatabaseFieldResolver? defaultFieldResolver;
  final DatabaseFieldResolver? fieldResolver;

  const ChihuahuaAssetEventParser([this.fieldResolver]);

  @override
  AssetUpdateNotification? parse(ServerEvent event) {
    final eventName = event.demuxEvent.isNotEmpty
        ? event.demuxEvent
        : (event.headers.event ?? '');

    final headers = event.headers.customHeaders;

    // Step 1: Check if event qualifies as an asset modification
    final isAssetEvent = _isAssetUpdateEventName(eventName) ||
        headers.containsKey('image_url') ||
        headers.containsKey('asset_url') ||
        headers.containsKey('remote_url');

    if (!isAssetEvent) return null;

    // Step 2: Validate and resolve Target Table
    final table = headers['table'] ?? headers['target_table'];
    if (table == null || table.isEmpty) {
      throw FormatException(
        'Asset event "$eventName" missing required header: "table" or "target_table".',
      );
    }

    // Step 3: Validate and resolve Record ID
    final recordId = _extractRecordId(event, headers);
    if (recordId == null || recordId.isEmpty) {
      throw FormatException(
        'Asset event "$eventName" missing required header: "record_id" or "id".',
      );
    }

    // Step 4: Validate and resolve Column Field Name
    final fieldName = headers['field'] ?? headers['field_name'];
    if (fieldName == null || fieldName.isEmpty) {
      throw FormatException(
        'Asset event "$eventName" missing required header: "field" or "field_name".',
      );
    }

    final resolver = fieldResolver ?? defaultFieldResolver;
    final field = resolver?.call(table, fieldName);
    if (field == null) {
      throw FormatException(
        'Unrecognized table or field "$table.$fieldName" in asset event "$eventName".',
      );
    }

    // Step 5: Validate and resolve Remote Asset URL
    final remoteUrl = _extractRemoteUrl(headers);
    if (remoteUrl == null || remoteUrl.isEmpty) {
      throw FormatException(
        'Asset event "$eventName" missing required header: "image_url", "asset_url", or "remote_url".',
      );
    }

    // Step 6: Extract optional subdirectory override
    final subDirectory = headers['sub_directory'];

    return AssetUpdateNotification(
      table: table,
      recordId: recordId,
      field: field,
      remoteUrl: remoteUrl,
      subDirectory: subDirectory,
      metadata: Map.unmodifiable(headers),
    );
  }

  /// Extracts record ID from custom headers or aggregate event identifiers.
  String? _extractRecordId(ServerEvent event, Map<String, String> headers) {
    return headers['record_id'] ??
        headers['id'] ??
        (event.aggregateId.isNotEmpty ? event.aggregateId : event.headers.actorUserId);
  }

  /// Extracts remote binary URL from custom headers.
  String? _extractRemoteUrl(Map<String, String> headers) {
    return headers['image_url'] ??
        headers['asset_url'] ??
        headers['remote_url'] ??
        headers['url'];
  }

  /// Evaluates whether an event name matches common asset update patterns.
  bool _isAssetUpdateEventName(String eventName) {
    final lower = eventName.toLowerCase();
    return lower.contains('asset') ||
        lower.contains('profile_photo') ||
        lower.contains('avatar') ||
        lower.contains('cover_art') ||
        lower.endsWith('.updated') ||
        lower == 'onassetupdate';
  }
}

// =============================================================================
// ASSET EVENT LISTENER
// =============================================================================

/// Production-ready event listener that hooks into the Chihuahua real-time pipeline.
///
/// Subscribes to Chihuahua [ServerEvent] notifications pushed over WebSocket,
/// orchestrates asset acquisition via [IAssetDownloadCoordinator], and provides
/// resilient SQLite queue fallback when direct downloads fail.
class AssetEventListener implements IAssetEventListener {
  final ChihuahuaClient? client;
  final IAssetDownloadCoordinator? downloadCoordinator;
  final OnAssetUpdateCallback? onAssetUpdateCallback;
  final IAssetEventParser<ServerEvent> parser;
  final IHydrationDatabase? db;
  final HydrationLogger logger;

  final StreamController<AssetUpdateNotification> _assetUpdateController =
      StreamController<AssetUpdateNotification>.broadcast();

  StreamSubscription<ServerEvent>? _subscription;

  AssetEventListener({
    this.client,
    this.downloadCoordinator,
    OnAssetUpdateCallback? onAssetUpdate,
    IAssetEventParser<ServerEvent>? parser,
    this.db,
    HydrationLogger? logger,
  })  : onAssetUpdateCallback = onAssetUpdate,
        parser = parser ?? ChihuahuaAssetEventParser(db?.resolveField),
        logger = logger ?? HydrationLogger.shared;

  // ===========================================================================
  // SUBSCRIPTION & STREAM MANAGEMENT
  // ===========================================================================

  /// Broadcast stream exposing parsed [AssetUpdateNotification] objects.
  @override
  Stream<AssetUpdateNotification> get onAssetUpdateStream =>
      _assetUpdateController.stream;

  /// Begins listening to Chihuahua server events on [eventStream] or [client].
  @override
  void startListening([Stream<dynamic>? eventStream]) {
    // Step 1: Cancel any active previous subscription
    stopListening();

    // Step 2: Resolve the event source stream
    final Stream<ServerEvent>? sourceStream = eventStream != null
        ? eventStream.cast<ServerEvent>()
        : client?.commandContext.eventBus.globalEvents;

    if (sourceStream == null) {
      throw StateError(
        'Cannot start listening: neither ChihuahuaClient nor eventStream provided.',
      );
    }

    _logStartedListening();

    // Step 3: Attach event and error listeners
    _subscription = sourceStream.listen(
      _handleServerEvent,
      onError: (error, stackTrace) {
        _logStreamError(error);
      },
    );
  }

  /// Cancels the active event subscription.
  @override
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Closes stream controllers and releases subscription resources.
  @override
  Future<void> dispose() async {
    stopListening();
    await _assetUpdateController.close();
  }

  // ===========================================================================
  // EVENT DISPATCH & HYDRATION PIPELINE
  // ===========================================================================

  /// Triggered when an asset update event is detected.
  ///
  /// Dispatches notification to [onAssetUpdateStream], attempts direct binary acquisition
  /// via [downloadCoordinator], and falls back to SQLite `hydration_queue` on transient errors.
  Future<void> onAssetUpdate(AssetUpdateNotification notification) async {
    // Step 1: Broadcast notification to stream consumers
    _assetUpdateController.add(notification);

    _logProcessingUpdate(notification);

    // Step 2: Attempt direct download via coordinator if available
    final coordinator = downloadCoordinator;
    if (coordinator != null) {
      try {
        await coordinator.hydrateAsset(
          table: notification.table,
          recordId: notification.recordId,
          field: notification.field,
          remoteUrl: notification.remoteUrl,
          subDirectory: notification.subDirectory ?? HttpHeaderConstants.defaultSubDir,
        );
      } on Object catch (error) {
        _logDirectDownloadFailed(notification.remoteUrl, error);

        // Step 3: Resilient Fallback - Enqueue task into SQLite hydration_queue
        await _enqueueFallbackTask(notification);
      }
    }

    // Step 4: Fire optional user callback if registered
    final callback = onAssetUpdateCallback;
    if (callback != null) {
      await callback(notification);
    }
  }

  // ===========================================================================
  // PRIVATE FALLBACK & EVENT HELPERS
  // ===========================================================================

  /// Enqueues a failed direct download task into SQLite `hydration_queue` for background retry.
  Future<void> _enqueueFallbackTask(AssetUpdateNotification notification) async {
    if (db == null) return;

    try {
      await db!.enqueueTask(
        targetTable: notification.table,
        recordId: notification.recordId,
        fieldName: notification.field.columnName,
        weight: PayloadWeight.heavyBlob,
        mode: HydrationMode.background,
        status: HydrationStatus.pending,
        remoteUrl: notification.remoteUrl,
      );
      _logFallbackEnqueued(notification.recordId);
    } catch (dbError) {
      _logFallbackEnqueueFailed(dbError);
    }
  }

  /// Internal subscriber callback that decodes incoming [ServerEvent] notifications.
  void _handleServerEvent(ServerEvent event) {
    try {
      final notification = parser.parse(event);
      if (notification != null) {
        unawaited(onAssetUpdate(notification));
      }
    } catch (e) {
      _logEventParsingError(e);
    }
  }

  // ===========================================================================
  // PRIVATE LOGGING HELPERS
  // ===========================================================================

  void _logStartedListening() {
    logger.info('Asset Listener', 'Started listening to Chihuahua server events.');
  }

  void _logStreamError(Object error) {
    logger.error(
      'Asset Listener',
      'ServerEvent stream encountered an error: $error',
    );
  }

  void _logProcessingUpdate(AssetUpdateNotification notification) {
    logger.info(
      'Asset Listener',
      'Processing asset update for ${notification.table}/${notification.recordId} (${notification.field.columnName}).',
      {'url': notification.remoteUrl},
    );
  }

  void _logDirectDownloadFailed(String remoteUrl, Object error) {
    logger.warning(
      'Asset Listener',
      'Direct asset download failed for "$remoteUrl": $error',
    );
  }

  void _logFallbackEnqueued(String recordId) {
    logger.info(
      'Asset Listener',
      'Enqueued failed asset for $recordId to hydration_queue for background retry.',
    );
  }

  void _logFallbackEnqueueFailed(Object dbError) {
    logger.error(
      'Asset Listener',
      'Failed to enqueue fallback task into hydration_queue: $dbError',
    );
  }

  void _logEventParsingError(Object error) {
    logger.error('Asset Listener', 'Error parsing server event: $error');
  }
}
