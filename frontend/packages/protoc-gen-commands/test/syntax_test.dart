import 'package:test/test.dart';
import 'package:protoc_plugin/src/gen/google/protobuf/compiler/plugin.pb.dart';
import 'package:protoc_plugin/src/gen/google/protobuf/descriptor.pb.dart';

// Import target file from your plugin's bin or lib folder
import '../bin/protoc-gen-commands.dart';

void main() {
  group('Helper Unit Tests', () {
    test('determineCommandType categorizes RPC prefixes correctly', () {
      expect(determineCommandType('GetPlaylists'), equals('CallCommand'));
      expect(determineCommandType('SendSong'), equals('CallCommand'));
      expect(determineCommandType('WatchSongs'), equals('WatchCommand'));
      expect(determineCommandType('SyncSongDetail'), equals('SyncCommand'));
      expect(determineCommandType('DeletePlaylist'), equals('BaseCommand'));
    });

    test('cleanType strips package qualifiers from Protobuf types', () {
      expect(cleanType('.app.v1.GetSongRequest'), equals('GetSongRequest'));
      expect(cleanType('SongDTO'), equals('SongDTO'));
    });
  });

  group('Code Generation Integration Tests', () {
    test('Generates DTO wrappers only for messages ending with DTO', () {
      final request = CodeGeneratorRequest()
        ..fileToGenerate.add('music.proto')
        ..protoFile.add(
          FileDescriptorProto()
            ..name = 'music.proto'
            ..messageType.addAll([
              DescriptorProto()..name = 'SongDTO',
              DescriptorProto()..name = 'GetSongRequest',
            ]),
        );

      final response = generatePluginResponse(request);

      expect(response.file.length, equals(1));
      final generatedContent = response.file.first.content;

      expect(generatedContent, contains('class SongDTOWrapper'));
      expect(generatedContent, isNot(contains('class GetSongRequestWrapper')));
    });

    test('Categorizes Get, Watch, and Sync commands in service output', () {
      final request = CodeGeneratorRequest()
        ..fileToGenerate.add('service.proto')
        ..protoFile.add(
          FileDescriptorProto()
            ..name = 'service.proto'
            ..service.add(
              ServiceDescriptorProto()
                ..name = 'MusicService'
                ..method.addAll([
                  MethodDescriptorProto()
                    ..name = 'GetSong'
                    ..inputType = '.app.v1.GetSongRequest'
                    ..outputType = '.app.v1.GetSongResponse',
                  MethodDescriptorProto()
                    ..name = 'WatchSongs'
                    ..inputType = '.app.v1.WatchSongsRequest'
                    ..outputType = '.app.v1.WatchSongsResponse',
                  MethodDescriptorProto()
                    ..name = 'SyncSongs'
                    ..inputType = '.app.v1.SyncSongsRequest'
                    ..outputType = '.app.v1.SyncSongsResponse',
                ]),
            ),
        );

      final response = generatePluginResponse(request);
      final content = response.file.first.content;

      // Check Get -> CallCommand
      expect(content, contains('class GetSongCommand'));
      expect(content, contains('final String commandCategory = "CallCommand";'));
      expect(content, contains('final GetSongRequest request;'));

      // Check Watch -> WatchCommand
      expect(content, contains('class WatchSongsCommand'));
      expect(content, contains('final String commandCategory = "WatchCommand";'));

      // Check Sync -> SyncCommand
      expect(content, contains('class SyncSongsCommand'));
      expect(content, contains('final String commandCategory = "SyncCommand";'));
    });
  });
}

