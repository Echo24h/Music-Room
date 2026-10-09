import 'package:meta/meta.dart';
import '../../annotations/hydration_annotation.dart';

/// Router responsible for resolving and dispatching HTTP asset/image requests
/// through the unified backend/middleware gateway (e.g. Envoy reverse proxy).
///
/// **Middleware Architecture**:
/// Because the architecture uses a middleware reverse proxy, the URL of the
/// image server is identical to the backend middleware URL. The client does not
/// talk to a disparate image server domain; instead, all asset routes (e.g. `/images/...`)
/// are routed directly to the backend middleware, which handles routing to the
/// underlying storage or image service.
class AssetRouter {
  /// Base URL of the backend / middleware gateway (e.g. `http://127.0.0.1:8080`).
  final Uri? baseUrl;

  /// Exposes the backend middleware base URI.
  Uri? get middlewareUri => baseUrl;

  /// Optional custom path rewrite/mapping table.
  final Map<String, String> _customRouteMappings = {};

  AssetRouter({
    Uri? baseUrl,
    Uri? middlewareUri,
  }) : baseUrl = middlewareUri ?? baseUrl;

  /// Creates an [AssetRouter] directly from a backend or middleware URI.
  ///
  /// Automatically normalizes WebSocket endpoints (`ws://`, `wss://`)
  /// to their HTTP equivalents (`http://`, `https://`) and removes socket path suffixes.
  factory AssetRouter.fromMiddlewareUri(Uri middlewareUri) {
    final scheme = switch (middlewareUri.scheme) {
      'ws' || 'grpc' => 'http',
      'wss' || 'grpcs' => 'https',
      _ => middlewareUri.scheme.isEmpty ? 'http' : middlewareUri.scheme,
    };

    final normalized = Uri(
      scheme: scheme,
      host: middlewareUri.host,
      port: middlewareUri.hasPort ? middlewareUri.port : null,
      userInfo: middlewareUri.userInfo.isNotEmpty ? middlewareUri.userInfo : null,
    );

    return AssetRouter(baseUrl: normalized);
  }

  /// Creates an [AssetRouter] directly from a backend or middleware URL string.
  @Deprecated('Use AssetRouter.fromMiddlewareUri(Uri.parse(url)) instead')
  factory AssetRouter.fromBackendUrl(String url) {
    return AssetRouter.fromMiddlewareUri(Uri.parse(url));
  }

  // ===========================================================================
  // ROUTE RESOLUTION & ALIAS MAPPINGS
  // ===========================================================================

  /// Registers a custom route rewrite pattern (e.g., prefix aliases).
  @visibleForTesting
  void registerRoute(String pattern, String targetUrl) {
    _customRouteMappings[pattern] = targetUrl;
  }

  /// Resolves an asset path or URL into a fully-qualified [Uri] pointing to the middleware.
  Uri resolveUrl(String pathOrUrl) {
    // Step 1: Check for registered aliases or path rewrites
    if (_customRouteMappings.containsKey(pathOrUrl)) {
      return resolveUrl(_customRouteMappings[pathOrUrl]!);
    }

    // Step 2: If the input is already an absolute URI with scheme, return as is
    final parsed = Uri.tryParse(pathOrUrl);
    if (parsed != null && parsed.hasScheme) {
      return parsed;
    }

    // Step 3: If no base URL is configured, parse input directly
    if (baseUrl == null) {
      return Uri.parse(pathOrUrl);
    }

    // Step 4: Resolve relative asset path against the backend middleware base URL
    final cleanPath = pathOrUrl.startsWith('/') ? pathOrUrl.substring(1) : pathOrUrl;
    return baseUrl!.resolve(cleanPath);
  }

  // ===========================================================================
  // ROUTE GENERATION HELPERS
  // ===========================================================================

  /// Generates a standardized image route for a specific record field on the middleware.
  String buildImagePath({
    required String table,
    required String recordId,
    required DatabaseField field,
    String extension = 'png',
  }) {
    return '/images/$table/$recordId/${field.columnName}.$extension';
  }

  /// Generates a fully-resolved [Uri] for a specific record field on the backend middleware.
  Uri buildImageUrl({
    required String table,
    required String recordId,
    required DatabaseField field,
    String extension = 'png',
  }) {
    // Step 1: Compose the standardized logical route path
    final path = buildImagePath(
      table: table,
      recordId: recordId,
      field: field,
      extension: extension,
    );

    // Step 2: Resolve path against middleware base URL
    return resolveUrl(path);
  }
}
