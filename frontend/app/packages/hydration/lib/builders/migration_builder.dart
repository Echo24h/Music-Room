import 'dart:async';
import 'package:build/build.dart';
import 'package:glob/glob.dart';

Builder migrationRegistryBuilder(BuilderOptions options) => MigrationRegistryBuilder();

class MigrationRegistryBuilder implements Builder {
  @override
  final buildExtensions = const {
    r'$lib$': ['core/database/database.migrations.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    // 1. Scan for all .sql files in assets/migrations/
    final migrationGlob = Glob('assets/migrations/*.sql');
    final assetIds = await buildStep.findAssets(migrationGlob).toList();

    // 2. Extract filenames and sort
    final filenames = assetIds.map((id) => id.pathSegments.last).toList()..sort();

    // 3. Validate strict sequential naming: 0001_to_0002_*.sql
    final pattern = RegExp(r'^(\d{4})_to_(\d{4})_.*\.sql$');
    var expectedFrom = 1;

    for (final filename in filenames) {
      final match = pattern.firstMatch(filename);
      if (match == null) {
        log.severe(
          'Invalid migration filename: "$filename". '
          'Format must be: 0001_to_0002_description.sql',
        );
        throw StateError('Invalid migration filename: $filename');
      }

      final fromVersion = int.parse(match.group(1)!);
      final toVersion = int.parse(match.group(2)!);

      if (fromVersion != expectedFrom || toVersion != expectedFrom + 1) {
        final expectedStep =
            '${expectedFrom.toString().padLeft(4, '0')} to ${(expectedFrom + 1).toString().padLeft(4, '0')}';
        log.severe(
          'Broken migration sequence at "$filename". Expected version step: $expectedStep',
        );
        throw StateError('Broken migration sequence at $filename');
      }
      expectedFrom = toVersion;
    }

    // 4. Generate the code buffer as part of database.dart
    final buffer = StringBuffer()
      ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
      ..writeln('// Generated via build_runner (migrationRegistryBuilder)')
      ..writeln()
      ..writeln("part of 'database.dart';")
      ..writeln()
      ..writeln('/// Automatically generated migration files discovered by build_runner.')
      ..writeln('abstract final class MigrationRegistry {')
      ..writeln('  static const List<String> files = [');

    for (final filename in filenames) {
      buffer.writeln("    'assets/migrations/$filename',");
    }

    buffer
      ..writeln('  ];')
      ..writeln()
      ..writeln('  static int get targetSchemaVersion => 1 + files.length;')
      ..writeln()
      ..writeln('  static Future<List<String>> loadStatements(String assetPath) async {')
      ..writeln('    final rawSql = await rootBundle.loadString(assetPath);')
      ..writeln('    return _parseStatements(rawSql);')
      ..writeln('  }')
      ..writeln()
      ..writeln('  static List<String> _parseStatements(String rawSql) {')
      ..writeln("    final withoutComments = rawSql.replaceAll(RegExp(r'--[^\\r\\n]*'), '');")
      ..writeln('    return withoutComments')
      ..writeln("        .split(';')")
      ..writeln('        .map((s) => s.trim())')
      ..writeln('        .where((s) => s.isNotEmpty)')
      ..writeln('        .toList();')
      ..writeln('  }')
      ..writeln('}');

    // 5. Emit lib/core/database/database.migrations.dart
    final outputId = AssetId(
      buildStep.inputId.package,
      'lib/core/database/database.migrations.dart',
    );

    await buildStep.writeAsString(outputId, buffer.toString());
  }
}
