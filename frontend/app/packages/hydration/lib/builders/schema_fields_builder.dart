import 'dart:async';
import 'package:build/build.dart';
import 'package:glob/glob.dart';

Builder schemaFieldsBuilder(BuilderOptions options) => SchemaFieldsBuilder();

// Tables reserved for internal database infrastructure
const _ignoredTables = {'hydration_queue', 'app_metadata', 'schema_migrations', 'drift_migrations'};

class SchemaFieldsBuilder implements Builder {
  @override
  Map<String, List<String>> get buildExtensions => const {
    r'$lib$': ['core/database/database.fields.dart'],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    final assetIds = await buildStep.findAssets(Glob('lib/**.{drift,sql}')).toList();
    if (assetIds.isEmpty) return;

    final tableRegex = RegExp(
      r"""CREATE\s+TABLE\s+["`']?([a-zA-Z0-9_]+)["`']?\s*\(([\s\S]*?)\)(?:\s*WITH\s+[a-zA-Z0-9_.]+)?(?:\s*AS\s+[a-zA-Z0-9_]+)?;""",
      caseSensitive: false,
    );

    final tables = <_TableDef>[];

    for (final id in assetIds) {
      final rawContent = await buildStep.readAsString(id);
      final content = _cleanBlockComments(rawContent);

      for (final match in tableRegex.allMatches(content)) {
        final rawTableName = match.group(1)!;

        // Skip internal infrastructure tables
        if (_ignoredTables.contains(rawTableName.toLowerCase())) {
          continue;
        }

        final body = match.group(2)!;

        final columns = <_ColumnDef>[];
        for (final line in body.split('\n')) {
          final col = _parseColumn(line, rawTableName);
          if (col != null) columns.add(col);
        }

        // Auto-inject hydration_status if not explicitly defined
        final hasHydrationStatus = columns.any((c) => c.sqlName == 'hydration_status');
        if (!hasHydrationStatus) {
          columns.add(
            _ColumnDef(
              sqlName: 'hydration_status',
              dartName: 'hydrationStatus',
              dartType: 'HydrationStatus',
              isNullable: false,
              isPrimaryKey: false,
              isHydrated: false,
              payloadWeight: 'PayloadWeight.scalar',
            ),
          );
        }

        final singularPascal = _toPascalCase(
          rawTableName.endsWith('s')
              ? rawTableName.substring(0, rawTableName.length - 1)
              : rawTableName,
        );

        tables.add(
          _TableDef(
            sqlTableName: rawTableName,
            dartGetterName: _toCamelCase(rawTableName),
            enumName: '${singularPascal}Field',
            columns: columns,
          ),
        );
      }
    }

    if (tables.isEmpty) return;

    final buffer = StringBuffer();
    buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND');
    buffer.writeln();
    buffer.writeln("part of 'database.dart';");
    buffer.writeln();

    // Generated Table Enums
    for (final table in tables) {
      buffer.writeln('enum ${table.enumName} implements DatabaseField {');
      for (final col in table.columns) {
        buffer.writeln("  ${col.dartName}('${col.sqlName}', ${col.payloadWeight}),");
      }
      buffer.writeln(';');
      buffer.writeln();
      buffer.writeln('  const ${table.enumName}(this.columnName, this.weight);');
      buffer.writeln();
      buffer.writeln('  @override');
      buffer.writeln("  String get tableName => '${table.sqlTableName}';");
      buffer.writeln();
      buffer.writeln('  @override');
      buffer.writeln('  final String columnName;');
      buffer.writeln();
      buffer.writeln('  @override');
      buffer.writeln('  final PayloadWeight weight;');
      buffer.writeln('}');
      buffer.writeln();
    }

    // GeneratedTableSelectors
    buffer.writeln(
      'typedef DriftTableSelector = TableInfo<Table, dynamic> Function(AppDatabase db);',
    );
    buffer.writeln();
    buffer.writeln('abstract final class GeneratedTableSelectors {');
    buffer.writeln('  static final Map<String, DriftTableSelector> tableMap = {');

    for (final table in tables) {
      buffer.writeln("    '${table.sqlTableName}': (db) => db.${table.dartGetterName},");
    }

    buffer.writeln('  };');
    buffer.writeln();
    buffer.writeln('  static DriftTableSelector resolve(String tableName) {');
    buffer.writeln('    final selector = tableMap[tableName];');
    buffer.writeln('    if (selector == null) {');
    buffer.writeln(
      "      throw ArgumentError('Table \"\$tableName\" is not registered in GeneratedTableSelectors.');",
    );
    buffer.writeln('    }');
    buffer.writeln('    return selector;');
    buffer.writeln('  }');
    buffer.writeln('}');
    buffer.writeln();

    // GeneratedTableRegistry
    buffer.writeln('abstract final class GeneratedTableRegistry {');
    buffer.writeln('  /// All registered DatabaseField enum values grouped by SQL table name.');
    buffer.writeln('  static final Map<String, List<DatabaseField>> fieldsByTable = {');
    for (final table in tables) {
      buffer.writeln("    '${table.sqlTableName}': ${table.enumName}.values,");
    }
    buffer.writeln('  };');
    buffer.writeln();

    buffer.writeln('  /// Resolves a typed DatabaseField from table name and column name.');
    buffer.writeln('  static DatabaseField? resolveField(String tableName, String columnName) {');
    buffer.writeln('    final fields = fieldsByTable[tableName];');
    buffer.writeln('    if (fields == null) return null;');
    buffer.writeln('    for (final field in fields) {');
    buffer.writeln('      if (field.columnName == columnName) return field;');
    buffer.writeln('    }');
    buffer.writeln('    return null;');
    buffer.writeln('  }');
    buffer.writeln();

    buffer.writeln(
      '  /// Generates default non-null insert values for sparse records of [tableName].',
    );
    buffer.writeln(
      '  static Map<String, dynamic> generateSparseDefaults(String tableName, String id) {',
    );
    buffer.writeln('    switch (tableName) {');
    for (final table in tables) {
      final nonNullCols = table.columns
          .where((c) => !c.isNullable && !c.isPrimaryKey && c.sqlName != 'hydration_status')
          .toList();
      buffer.writeln("      case '${table.sqlTableName}':");
      buffer.writeln('        return {');
      for (final col in nonNullCols) {
        final val = _generateDefaultValueExpr(col, table.sqlTableName);
        buffer.writeln("          '${col.sqlName}': $val,");
      }
      buffer.writeln('        };');
    }
    buffer.writeln('      default:');
    buffer.writeln('        return const <String, dynamic>{};');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln();

    buffer.writeln(
      '  /// Parses a raw server payload map into a typed `Map<DatabaseField, dynamic>`.',
    );
    buffer.writeln(
      '  static Map<DatabaseField, dynamic> parsePatch(String tableName, Map<String, dynamic> rawPatch) {',
    );
    buffer.writeln('    final fields = fieldsByTable[tableName];');
    buffer.writeln('    if (fields == null) return const <DatabaseField, dynamic>{};');
    buffer.writeln('    final typed = <DatabaseField, dynamic>{};');
    buffer.writeln('    for (final field in fields) {');
    buffer.writeln("      if (field.columnName == 'id') continue;");
    buffer.writeln('      if (rawPatch.containsKey(field.columnName)) {');
    buffer.writeln('        typed[field] = rawPatch[field.columnName];');
    buffer.writeln('      }');
    buffer.writeln('    }');
    buffer.writeln('    return typed;');
    buffer.writeln('  }');
    buffer.writeln('}');

    final outputId = AssetId(buildStep.inputId.package, 'lib/core/database/database.fields.dart');

    await buildStep.writeAsString(outputId, buffer.toString());
  }

  static String _generateDefaultValueExpr(_ColumnDef col, String tableName) {
    final singularPascal = _toPascalCase(
      tableName.endsWith('s') ? tableName.substring(0, tableName.length - 1) : tableName,
    );
    final colName = col.sqlName.toLowerCase();
    final dType = col.dartType.replaceAll('?', '');

    if (dType == 'String') {
      if (colName == 'title' || colName == 'name') {
        final label = tableName == 'songs' ? 'Track' : singularPascal;
        return "'$label \$id'";
      } else if (colName == 'artist') {
        return "'Unknown Artist'";
      } else if (colName == 'handle') {
        return "'user_\$id'";
      } else {
        return "''";
      }
    } else if (dType == 'int') {
      if (colName.endsWith('_at')) {
        return 'DateTime.now().millisecondsSinceEpoch';
      }
      return '0';
    } else if (dType == 'double') {
      return '0.0';
    } else if (dType == 'bool') {
      return 'false';
    } else if (dType == 'Uint8List') {
      return 'const <int>[]';
    } else if (dType == 'HydrationStatus') {
      return 'HydrationStatus.pending.index';
    }
    return "''";
  }

  static String _cleanBlockComments(String sql) {
    return sql.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  }

  static String _toCamelCase(String snake) {
    final parts = snake.replaceAll(RegExp(r"""["`']"""), '').split('_');
    if (parts.isEmpty) return '';
    return parts.first.toLowerCase() +
        parts
            .skip(1)
            .map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1).toLowerCase())
            .join('');
  }

  static String _toPascalCase(String snake) {
    final camel = _toCamelCase(snake);
    if (camel.isEmpty) return '';
    return camel[0].toUpperCase() + camel.substring(1);
  }

  static _ColumnDef? _parseColumn(String line, String tableName) {
    final lowerLine = line.toLowerCase();
    final isHydrated = lowerLine.contains('@hydrate');

    // Strip line comments and trailing commas for column definition parsing
    final cleanLine = line.replaceAll(RegExp(r'--[^\n]*'), '').trim().replaceAll(RegExp(r',$'), '');
    if (cleanLine.isEmpty) return null;

    final upper = cleanLine.toUpperCase();
    if (upper.startsWith('PRIMARY KEY') ||
        upper.startsWith('FOREIGN KEY') ||
        upper.startsWith('UNIQUE') ||
        upper.startsWith('CHECK') ||
        upper.startsWith('CONSTRAINT')) {
      return null;
    }

    final match = RegExp(r"""^["`']?([a-zA-Z0-9_]+)["`']?\s+(.+)$""").firstMatch(cleanLine);
    if (match == null) return null;

    final rawColName = match.group(1)!;
    final colDef = match.group(2)!.trim();
    final upperDef = colDef.toUpperCase();

    final isPrimaryKey = upperDef.contains('PRIMARY KEY');
    final isNullable = !upperDef.contains('NOT NULL') && !isPrimaryKey;

    // Compile-time check: Hydrated fields must be nullable
    if (isHydrated && !isNullable) {
      throw StateError(
        'Invalid Hydration Schema in table "$tableName": Column "$rawColName" is marked '
        'with @hydrate but is declared as NOT NULL or PRIMARY KEY. '
        'Hydrated fields must be nullable so sparse records can be stored before remote fetching.',
      );
    }

    String dartType = 'dynamic';
    if (rawColName == 'hydration_status') {
      dartType = 'HydrationStatus';
    } else if (upperDef.contains('INT')) {
      dartType = 'int';
    } else if (upperDef.contains('TEXT')) {
      dartType = 'String';
    } else if (upperDef.contains('REAL') || upperDef.contains('DOUBLE')) {
      dartType = 'double';
    } else if (upperDef.contains('BLOB')) {
      dartType = 'Uint8List';
    } else if (upperDef.contains('BOOL')) {
      dartType = 'bool';
    }

    // Determine payload weight (explicit tag or BLOB inference)
    var payloadWeight = 'PayloadWeight.scalar';
    if (lowerLine.contains('heavyblob') || lowerLine.contains('heavy_blob')) {
      payloadWeight = 'PayloadWeight.heavyBlob';
    } else if (lowerLine.contains('composite')) {
      payloadWeight = 'PayloadWeight.composite';
    } else if (upperDef.contains('BLOB')) {
      payloadWeight = 'PayloadWeight.heavyBlob';
    }

    return _ColumnDef(
      sqlName: rawColName,
      dartName: _toCamelCase(rawColName),
      dartType: isNullable ? '$dartType?' : dartType,
      isNullable: isNullable,
      isPrimaryKey: isPrimaryKey,
      isHydrated: isHydrated,
      payloadWeight: payloadWeight,
    );
  }
}

class _ColumnDef {
  final String sqlName;
  final String dartName;
  final String dartType;
  final bool isNullable;
  final bool isPrimaryKey;
  final bool isHydrated;
  final String payloadWeight;

  _ColumnDef({
    required this.sqlName,
    required this.dartName,
    required this.dartType,
    required this.isNullable,
    required this.isPrimaryKey,
    required this.isHydrated,
    required this.payloadWeight,
  });
}

class _TableDef {
  final String sqlTableName;
  final String dartGetterName;
  final String enumName;
  final List<_ColumnDef> columns;

  _TableDef({
    required this.sqlTableName,
    required this.dartGetterName,
    required this.enumName,
    required this.columns,
  });
}
