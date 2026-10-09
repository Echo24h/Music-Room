import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

void main() {
  group('AssetRouter Middleware URL Integration', () {
    const coverArtField = TestDatabaseField(
      tableName: 'albums',
      columnName: 'cover_art',
      weight: PayloadWeight.heavyBlob,
    );

    test('instantiates with HTTP middleware URL identically matching backend', () {
      final middlewareUri = Uri.parse('http://127.0.0.1:8080');
      final router = AssetRouter.fromMiddlewareUri(middlewareUri);

      expect(router.baseUrl, equals(Uri.parse('http://127.0.0.1:8080')));
    });

    test('normalizes WebSocket URI (ws://) to HTTP middleware URL', () {
      final wsUri = Uri.parse('ws://api.example.com:3000/realtime');
      final router = AssetRouter.fromMiddlewareUri(wsUri);

      expect(router.baseUrl, equals(Uri.parse('http://api.example.com:3000')));
    });

    test('normalizes Secure WebSocket URI (wss://) to HTTPS middleware URL', () {
      final wssUri = Uri.parse('wss://cloud.service.io/ws');
      final router = AssetRouter.fromMiddlewareUri(wssUri);

      expect(router.baseUrl, equals(Uri.parse('https://cloud.service.io')));
    });

    test('normalizes gRPC URI (grpc://) to HTTP middleware URL', () {
      final grpcUri = Uri.parse('grpc://127.0.0.1:50051');
      final router = AssetRouter.fromMiddlewareUri(grpcUri);

      expect(router.baseUrl, equals(Uri.parse('http://127.0.0.1:50051')));
    });

    test('normalizes Secure gRPC URI (grpcs://) to HTTPS middleware URL', () {
      final grpcsUri = Uri.parse('grpcs://api.music-room.com:50051');
      final router = AssetRouter.fromMiddlewareUri(grpcsUri);

      expect(router.baseUrl, equals(Uri.parse('https://api.music-room.com:50051')));
    });

    test('resolves relative image URLs directly against middleware gateway', () {
      final router = AssetRouter.fromMiddlewareUri(Uri.parse('http://10.0.2.2:8080'));
      final resolved = router.resolveUrl('/images/covers/album_123.jpg');

      expect(
        resolved,
        equals(Uri.parse('http://10.0.2.2:8080/images/covers/album_123.jpg')),
      );
    });

    test('buildImageUrl generates fully-resolved URL pointing to middleware', () {
      final router = AssetRouter.fromMiddlewareUri(Uri.parse('http://127.0.0.1:8080'));
      final url = router.buildImageUrl(
        table: 'albums',
        recordId: 'album_42',
        field: coverArtField,
        extension: 'webp',
      );

      expect(
        url.toString(),
        equals('http://127.0.0.1:8080/images/albums/album_42/cover_art.webp'),
      );
    });

    test('preserves fully-qualified external CDNs without alteration', () {
      final router = AssetRouter.fromMiddlewareUri(Uri.parse('http://127.0.0.1:8080'));
      final cdnUri = 'https://s3.amazonaws.com/my-bucket/artworks/cosmic.png';
      final resolved = router.resolveUrl(cdnUri);

      expect(resolved, equals(Uri.parse(cdnUri)));
    });
  });
}
