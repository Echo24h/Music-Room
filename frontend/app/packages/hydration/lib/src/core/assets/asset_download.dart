import 'dart:async';
import 'package:http/http.dart' as http;

import '../../annotations/hydration_annotation.dart';
import '../../contracts/_contracts.dart';
import '../../models/hydration.models.dart';
import 'asset_http_request.dart';
import 'asset_router.dart';

/// Orchestrates binary asset downloads, disk storage, and SQLite pointer updates.
///
/// Implements [IAssetDownloadCoordinator] to coordinate between:
/// 1. HTTP network fetching with optional URL resolution via [AssetRouter] (routing through the backend middleware).
/// 2. [IAssetStorageRepository] for filesystem persistence and pruning.
/// 3. [IAssetHydrationDao] for atomic database tracking and queue updates.
///
/// Asset invalidation and updates are driven push-style via WebSocket server events
/// (Chihuahua) rather than polling HTTP ETags.
class AssetDownloadCoordinator implements IAssetDownloadCoordinator {
  final IAssetHydrationDao dao;
  final IAssetStorageRepository storage;
  final http.Client _httpClient;
  final AssetRouter? router;
  final HydrationLogger logger;
  final int maxConcurrentDownloads;

  final Map<String, Future<void>> _inFlightDownloads = {};
  int _activeDownloads = 0;
  final List<Completer<void>> _waitingQueue = [];

  AssetDownloadCoordinator({
    required this.dao,
    required this.storage,
    http.Client? httpClient,
    this.router,
    HydrationLogger? logger,
    this.maxConcurrentDownloads = 3,
  })  : _httpClient = httpClient ?? http.Client(),
        logger = logger ?? HydrationLogger.shared;

  // ---------------------------------------------------------------------------
  // Public Hydration Pipeline
  // ---------------------------------------------------------------------------

  @override
  Future<void> hydrateAsset({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String remoteUrl,
    String subDirectory = HttpHeaderConstants.defaultSubDir,
    AssetDownloadProgress? onProgress,
  }) async {
    final cacheKey = '$table:$recordId:${field.columnName}:$remoteUrl';

    // In-flight deduplication: reuse active Future for duplicate requests
    if (_inFlightDownloads.containsKey(cacheKey)) {
      _logDeduplicationJoined(table, recordId, field.columnName, remoteUrl);
      return await _inFlightDownloads[cacheKey]!;
    }

    final future = _withConcurrencySlot(() => _executeHydrateAsset(
          table: table,
          recordId: recordId,
          field: field,
          remoteUrl: remoteUrl,
          subDirectory: subDirectory,
          onProgress: onProgress,
        ));

    _inFlightDownloads[cacheKey] = future;
    try {
      await future;
    } finally {
      _inFlightDownloads.remove(cacheKey);
    }
  }

  Future<void> _executeHydrateAsset({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String remoteUrl,
    required String subDirectory,
    AssetDownloadProgress? onProgress,
  }) async {
    _logDownloadBeginning(table, recordId, remoteUrl, subDirectory);

    // Step 1: Resolve URI using the asset router if configured
    final uri = router != null ? router!.resolveUrl(remoteUrl) : Uri.parse(remoteUrl);

    // Step 2: Build and validate strongly-typed HTTP request struct
    final httpRequest = AssetDownloadHttpRequest(
      table: table,
      recordId: recordId,
      field: field,
      uri: uri,
      subDirectory: subDirectory,
    );

    // Step 3: Stream binary payload directly via validated HTTP GET request
    final request = httpRequest.toHttpRequest();
    final streamedResponse = await _httpClient.send(request);

    // Step 4: Validate successful HTTP payload (2xx) and parse response metadata
    final validatedResponse = AssetDownloadHttpResponse.validate(streamedResponse, uri);

    // Step 5: Stream payload bytes directly to filesystem storage with zero RAM buffering
    final saveResult = await storage.saveAssetStream(
      subDirectory: subDirectory,
      recordId: recordId,
      byteStream: streamedResponse.stream,
      contentLength: validatedResponse.contentLength,
      contentType: validatedResponse.contentType,
      urlPath: uri.path,
      onProgress: onProgress,
    );

    // Step 5: Read existing local path before updating database
    final previousPath = await dao.fetchCurrentLocalPath(
      table: table,
      recordId: recordId,
      field: field,
    );

    // Step 6: Commit updated path and mark task completed in SQLite
    await dao.commitAssetHydration(
      table: table,
      recordId: recordId,
      field: field,
      relativePath: saveResult.relativePath,
    );

    // Step 7: Delete superseded local file if contents or filename changed
    await _evictPreviousAssetIfReplaced(
      previousPath: previousPath,
      currentPath: saveResult.relativePath,
    );

    _logHydratedSuccess(
      table: table,
      recordId: recordId,
      relativePath: saveResult.relativePath,
      contentHash: saveResult.contentHash,
    );
  }

  Future<T> _withConcurrencySlot<T>(Future<T> Function() action) async {
    while (_activeDownloads >= maxConcurrentDownloads) {
      final completer = Completer<void>();
      _waitingQueue.add(completer);
      await completer.future;
    }

    _activeDownloads++;
    try {
      return await action();
    } finally {
      _activeDownloads--;
      if (_waitingQueue.isNotEmpty) {
        _waitingQueue.removeAt(0).complete();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Network Helpers
  // ---------------------------------------------------------------------------

  /// Purges an obsolete asset file when a new revision introduces a new path.
  Future<void> _evictPreviousAssetIfReplaced({
    required String? previousPath,
    required String currentPath,
  }) async {
    if (previousPath != null && previousPath != currentPath) {
      await storage.deleteAsset(previousPath);
    }
  }

  // ===========================================================================
  // PRIVATE LOGGING HELPERS
  // ===========================================================================

  void _logDeduplicationJoined(String table, String recordId, String fieldName, String remoteUrl) {
    logger.info(
      'Asset Coordinator',
      'Deduplication: Joining in-flight download for "$remoteUrl" ($recordId).',
      {'table': table, 'recordId': recordId, 'field': fieldName},
    );
  }

  void _logDownloadBeginning(String table, String recordId, String remoteUrl, String subDirectory) {
    logger.info(
      'Asset Coordinator',
      'Beginning download for "$remoteUrl" (entity: $table/$recordId).',
      {'subDirectory': subDirectory},
    );
  }

  void _logHydratedSuccess({
    required String table,
    required String recordId,
    required String relativePath,
    required String contentHash,
  }) {
    logger.success(
      'Asset Coordinator',
      'Hydrated asset to disk: "$relativePath" for $recordId (hash: $contentHash).',
      {
        'table': table,
        'recordId': recordId,
        'path': relativePath,
        'hash': contentHash,
      },
    );
  }
}