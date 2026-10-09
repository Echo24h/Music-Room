import 'dart:io';
import 'package:http/http.dart' as http;
import '../../annotations/hydration_annotation.dart';

/// Strongly-typed request model encapsulating all protocol requirements and logic
/// for outgoing HTTP asset downloads (media, covers, avatars, waveforms)
/// that operate outside the Chihuahua Protobuf transport.
class AssetDownloadHttpRequest {
  /// The target database table the asset belongs to (e.g. 'songs', 'albums', 'user_profiles').
  final String table;

  /// The primary key identifier of the database record.
  final String recordId;

  /// The strongly typed column field definition.
  final DatabaseField field;

  /// The fully resolved target HTTP/HTTPS URI.
  final Uri uri;

  /// The destination subdirectory within disk storage.
  final String subDirectory;

  /// Optional ETag or cache token to issue conditional HTTP GETs (If-None-Match).
  final String? ifNoneMatchEtag;

  /// Optional Bearer authorization token if accessing a secured asset server.
  final String? authToken;

  /// Optional custom header overrides.
  final Map<String, String> extraHeaders;

  /// Maximum timeout duration for establishing and streaming the payload.
  final Duration timeout;

  AssetDownloadHttpRequest({
    required this.table,
    required this.recordId,
    required this.field,
    required this.uri,
    required this.subDirectory,
    this.ifNoneMatchEtag,
    this.authToken,
    this.extraHeaders = const {},
    this.timeout = const Duration(seconds: 30),
  }) {
    validate();
  }

  /// Validates all architectural and protocol requirements before dispatch.
  void validate() {
    if (!uri.hasScheme || (!uri.isScheme('http') && !uri.isScheme('https'))) {
      throw FormatException(
        'Invalid asset download URI: "$uri". Must be an absolute URI with http or https scheme.',
      );
    }
    if (table.trim().isEmpty) {
      throw ArgumentError.value(table, 'table', 'Table name cannot be empty.');
    }
    if (recordId.trim().isEmpty) {
      throw ArgumentError.value(recordId, 'recordId', 'Record ID cannot be empty.');
    }
  }

  /// Assembles and builds the concrete [http.Request] with strict, standardized headers.
  http.Request toHttpRequest() {
    final request = http.Request('GET', uri);

    // 1. Content negotiation: advertise binary media types based on field semantics
    request.headers[HttpHeaders.acceptHeader] = _resolveAcceptHeader(field.columnName);

    // 2. Client identification
    request.headers[HttpHeaders.userAgentHeader] = 'MusicRoom-AssetCoordinator/1.0';

    // 3. Entity tracing headers so upstream CDNs/image servers have exact context
    request.headers['X-Entity-Table'] = table;
    request.headers['X-Entity-Id'] = recordId;
    request.headers['X-Entity-Field'] = field.columnName;

    // 4. Conditional caching header
    if (ifNoneMatchEtag != null && ifNoneMatchEtag!.isNotEmpty) {
      request.headers[HttpHeaders.ifNoneMatchHeader] = ifNoneMatchEtag!;
    }

    // 5. Authorization header if required by protected asset storage
    if (authToken != null && authToken!.isNotEmpty) {
      request.headers[HttpHeaders.authorizationHeader] = 'Bearer $authToken';
    }

    // 6. Custom overrides
    request.headers.addAll(extraHeaders);

    return request;
  }

  /// Determines the appropriate HTTP Accept header based on field column semantics.
  static String _resolveAcceptHeader(String columnName) {
    final lower = columnName.toLowerCase();
    if (lower.contains('audio') || lower.contains('waveform') || lower.contains('sound')) {
      return 'audio/*, application/octet-stream;q=0.9, */*;q=0.8';
    }
    return 'image/*, application/octet-stream;q=0.9, */*;q=0.8';
  }
}

/// Represents the validated response metadata from an asset HTTP download.
class AssetDownloadHttpResponse {
  final int statusCode;
  final String? contentType;
  final int? contentLength;
  final String? etag;
  final Uri uri;

  AssetDownloadHttpResponse({
    required this.statusCode,
    this.contentType,
    this.contentLength,
    this.etag,
    required this.uri,
  });

  /// Validates that the response was successful (HTTP 2xx).
  ///
  /// Throws descriptive protocol exceptions for HTTP error states.
  static AssetDownloadHttpResponse validate(http.StreamedResponse response, Uri uri) {
    final status = response.statusCode;

    if (status >= HttpStatus.ok && status < HttpStatus.multipleChoices) {
      return AssetDownloadHttpResponse(
        statusCode: status,
        contentType: response.headers[HttpHeaders.contentTypeHeader],
        contentLength: response.contentLength,
        etag: response.headers[HttpHeaders.etagHeader],
        uri: uri,
      );
    }

    if (status == HttpStatus.notFound) {
      throw HttpException('Asset not found (HTTP 404) at $uri', uri: uri);
    }

    if (status == HttpStatus.unauthorized || status == HttpStatus.forbidden) {
      throw HttpException(
        'Access denied (HTTP $status) while fetching asset at $uri',
        uri: uri,
      );
    }

    throw HttpException(
      'Asset download failed with status $status for $uri',
      uri: uri,
    );
  }
}
