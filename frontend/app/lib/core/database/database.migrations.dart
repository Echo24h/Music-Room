// GENERATED CODE - DO NOT MODIFY BY HAND
// Generated via build_runner (migrationRegistryBuilder)

part of 'database.dart';

/// Automatically generated migration files discovered by build_runner.
abstract final class MigrationRegistry {
  static const List<String> files = [
  ];

  static int get targetSchemaVersion => 1 + files.length;

  static Future<List<String>> loadStatements(String assetPath) async {
    final rawSql = await rootBundle.loadString(assetPath);
    return _parseStatements(rawSql);
  }

  static List<String> _parseStatements(String rawSql) {
    final withoutComments = rawSql.replaceAll(RegExp(r'--[^\r\n]*'), '');
    return withoutComments
        .split(';')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
