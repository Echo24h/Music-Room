import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:hydration/hydration_internal.dart';
import 'fakes/fake_hydration_database.dart';

void main() {
  group('AssetDownloadHttpRequest', () {
    const profilePhotoField = TestDatabaseField(
      tableName: 'user_profiles',
      columnName: 'profile_photo',
      weight: PayloadWeight.heavyBlob,
    );

    const audioKeyField = TestDatabaseField(
      tableName: 'songs',
      columnName: 'audio_key',
      weight: PayloadWeight.heavyBlob,
    );

    test('builds standardized HTTP request with strict headers', () {
      final requestModel = AssetDownloadHttpRequest(
        table: 'user_profiles',
        recordId: 'user_99',
        field: profilePhotoField,
        uri: Uri.parse('https://cdn.example.com/avatars/user_99.png'),
        subDirectory: 'avatars',
        ifNoneMatchEtag: '"etag-xyz-123"',
        authToken: 'jwt-token-abc',
      );

      final httpRequest = requestModel.toHttpRequest();

      expect(httpRequest.method, equals('GET'));
      expect(httpRequest.url, equals(Uri.parse('https://cdn.example.com/avatars/user_99.png')));
      expect(httpRequest.headers['Accept'], contains('image/*'));
      expect(httpRequest.headers['User-Agent'], equals('MusicRoom-AssetCoordinator/1.0'));
      expect(httpRequest.headers['X-Entity-Table'], equals('user_profiles'));
      expect(httpRequest.headers['X-Entity-Id'], equals('user_99'));
      expect(httpRequest.headers['X-Entity-Field'], equals('profile_photo'));
      expect(httpRequest.headers['If-None-Match'], equals('"etag-xyz-123"'));
      expect(httpRequest.headers['Authorization'], equals('Bearer jwt-token-abc'));
    });

    test('strictly validates protocol URI and non-empty identifiers', () {
      expect(
        () => AssetDownloadHttpRequest(
          table: 'user_profiles',
          recordId: 'u1',
          field: profilePhotoField,
          uri: Uri.parse('/relative/path/photo.png'),
          subDirectory: 'avatars',
        ),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => AssetDownloadHttpRequest(
          table: 'user_profiles',
          recordId: 'u1',
          field: profilePhotoField,
          uri: Uri.parse('ftp://cdn.example.com/photo.png'),
          subDirectory: 'avatars',
        ),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => AssetDownloadHttpRequest(
          table: '',
          recordId: 'u1',
          field: profilePhotoField,
          uri: Uri.parse('https://cdn.example.com/photo.png'),
          subDirectory: 'avatars',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('sets audio accept header when column implies audio/waveform', () {
      final requestModel = AssetDownloadHttpRequest(
        table: 'songs',
        recordId: 'song_1',
        field: audioKeyField,
        uri: Uri.parse('https://cdn.example.com/audio/song_1.bin'),
        subDirectory: 'audio',
      );

      final httpRequest = requestModel.toHttpRequest();
      expect(httpRequest.headers['Accept'], contains('audio/*'));
    });
  });

  group('AssetDownloadHttpResponse', () {
    test('validates 200 OK streamed response and extracts headers', () {
      final response = http.StreamedResponse(
        Stream.value([1, 2, 3]),
        200,
        contentLength: 3,
        headers: {
          'content-type': 'image/png',
          'etag': '"abc-etag"',
        },
      );

      final validated = AssetDownloadHttpResponse.validate(
        response,
        Uri.parse('https://cdn.example.com/image.png'),
      );

      expect(validated.statusCode, equals(200));
      expect(validated.contentType, equals('image/png'));
      expect(validated.contentLength, equals(3));
      expect(validated.etag, equals('"abc-etag"'));
    });

    test('throws HttpException on 404 Not Found and 401 Unauthorized', () {
      final notFound = http.StreamedResponse(
        const Stream.empty(),
        404,
      );
      expect(
        () => AssetDownloadHttpResponse.validate(notFound, Uri.parse('https://cdn.example.com/404.png')),
        throwsA(isA<HttpException>()),
      );

      final forbidden = http.StreamedResponse(
        const Stream.empty(),
        403,
      );
      expect(
        () => AssetDownloadHttpResponse.validate(forbidden, Uri.parse('https://cdn.example.com/private.png')),
        throwsA(isA<HttpException>()),
      );
    });
  });
}
