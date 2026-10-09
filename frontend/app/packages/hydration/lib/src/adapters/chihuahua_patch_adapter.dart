import 'dart:convert';
import 'dart:io';

import 'package:chihuahua/chihuahua.dart';
import 'package:http/http.dart' as http;
import '../contracts/_contracts.dart';

/// Production adapter connecting Chihuahua's transport and RPC services to the [PatchApiClient] contract.
///
/// Dispatches patch requests directly through [ChihuahuaClient.fetchPatch] when connected,
/// with fallback to an HTTP endpoint when configured.
/// Contains zero hardcoded domain models or synthetic fallback data.
class ChihuahuaPatchAdapter implements PatchApiClient {
  /// The primary Chihuahua client instance managing transport, auth, and state.
  final ChihuahuaClient chihuahuaClient;

  final http.Client _httpClient;
  final Uri? patchEndpoint;
  final String Function()? clientIdProvider;
  final dynamic Function()? ackSequenceIdProvider;

  ChihuahuaPatchAdapter({
    required this.chihuahuaClient,
    http.Client? httpClient,
    this.patchEndpoint,
    this.clientIdProvider,
    this.ackSequenceIdProvider,
  }) : _httpClient = httpClient ?? http.Client();

  @override
  Future<List<Map<String, dynamic>>> fetchPatch({
    required String table,
    List<String>? ids,
    Set<String>? fieldMask,
    Map<String, Set<String>>? requests,
  }) async {
    final idList = ids ?? requests?.keys.toList() ?? [];
    final fields = fieldMask ?? requests?.values.expand((f) => f).toSet() ?? {};

    Object? lastError;

    // 1. Primary: Use Chihuahua client native fetchPatch when connected
    if (chihuahuaClient.connectionState == ChihuahuaState.connected) {
      try {
        final patches = await chihuahuaClient.fetchPatch(
          table: table,
          ids: idList,
          fieldMask: fields,
        );
        return patches.map((p) {
          final dynamicFields =
              (p.fields?.toProto3Json() as Map<String, dynamic>?) ?? <String, dynamic>{};
          return <String, dynamic>{
            'id': p.aggregateId,
            'sequence_id': p.sequenceId,
            ...dynamicFields,
          };
        }).toList();
      } catch (e) {
        lastError = e;
      }
    }

    // 2. If Chihuahua commandContext has a custom registered patch service, delegate to it
    if (chihuahuaClient.commandContext.hasService<PatchApiClient>()) {
      final service = chihuahuaClient.commandContext.service<PatchApiClient>();
      if (!identical(service, this)) {
        return await service.fetchPatch(
          table: table,
          ids: ids,
          fieldMask: fieldMask,
          requests: requests,
        );
      }
    }

    // 3. Perform HTTP call to the patch endpoint if configured
    final uri = patchEndpoint ?? _resolvePatchUri();
    if (uri != null) {
      try {
        final requestBody = jsonEncode({
          'table': table,
          'ids': idList,
          'field_mask': fields.toList(),
          if (requests != null)
            'requests': requests.map((k, v) => MapEntry(k, v.toList())),
        });

        final headers = <String, String>{
          'content-type': 'application/json',
          'accept': 'application/json',
        };

        final clientId = clientIdProvider?.call();
        if (clientId != null && clientId.isNotEmpty) {
          headers['x-client-id'] = clientId;
        }
        final ackSeq = ackSequenceIdProvider?.call();
        if (ackSeq != null) {
          headers['x-ack-sequence-id'] = ackSeq.toString();
        }

        final response = await _httpClient
            .post(
              uri,
              headers: headers,
              body: requestBody,
            )
            .timeout(const Duration(seconds: 5));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          if (decoded is List) {
            return decoded.cast<Map<String, dynamic>>();
          }
        } else {
          lastError = HttpException(
            'Patch request failed with HTTP ${response.statusCode}: ${response.body}',
            uri: uri,
          );
        }
      } catch (e) {
        lastError = e;
      }
    }

    // 4. Strict failure: If no data could be fetched, rethrow the error or throw SocketException.
    if (lastError != null) {
      throw lastError;
    }

    throw SocketException(
      'Unable to fetch patch for "$table": Chihuahua client is not connected '
      'and no valid patch endpoint responded.',
    );
  }

  /// Resolves the HTTP patch URI from the Chihuahua client configuration.
  Uri? _resolvePatchUri() {
    try {
      final base = (chihuahuaClient as dynamic).config?.serverUri as Uri?;
      if (base != null) {
        final scheme = switch (base.scheme) {
          'wss' || 'grpcs' || 'https' => 'https',
          'ws' || 'grpc' || 'http' => 'http',
          _ => base.scheme.isEmpty ? 'http' : base.scheme,
        };
        return Uri(
          scheme: scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
          path: '/api/patch',
        );
      }
    } catch (_) {}
    return null;
  }
}
