import 'package:drift/drift.dart';
import 'package:hydration/hydration.dart';
import '../database.dart';

/// Centralizes rules and detection logic for SQLite columns that store
/// local filesystem paths for downloaded binary assets.
///
/// Replaces ad-hoc string comparisons with a two-tiered, schema-driven evaluation:
/// 1. **Schema Metadata**: Evaluates if the column corresponds to a registered
///    [PayloadWeight.heavyBlob] field in [GeneratedTableRegistry] (or its
///    `_local_path` companion).
/// 2. **Naming Conventions**: Matches standard path suffixes (`_local_path`, `_path`)
///    or the explicit column name `relativePath` for string columns ([DriftSqlType.string]).
abstract final class AssetPathColumnMatcher {
  /// Primary suffix indicating a column stores a local filesystem path.
  static const String localPathSuffix = '_local_path';

  /// General suffix indicating a column stores a file or resource path.
  static const String pathSuffix = '_path';

  /// Specific column name commonly used for asset relative paths.
  static const String relativePathColumn = 'relativePath';

  /// Standard recognized suffixes for path columns.
  static const List<String> recognizedPathSuffixes = [
    localPathSuffix,
    pathSuffix,
  ];

  /// Standard recognized exact column names.
  static const List<String> recognizedExactColumnNames = [
    relativePathColumn,
  ];

  /// Determines whether [column] on [tableName] stores a local asset path.
  static bool isAssetPathColumn({
    required String tableName,
    required GeneratedColumn column,
  }) {
    // Asset storage paths in SQLite must always be stored in string columns.
    if (column.type != DriftSqlType.string) {
      return false;
    }

    final columnName = column.name;

    // 1. Schema check: match against table fields defined as heavyBlob in GeneratedTableRegistry
    final fields = GeneratedTableRegistry.fieldsByTable[tableName] ?? const [];
    for (final field in fields) {
      if (field.weight == PayloadWeight.heavyBlob) {
        if (columnName == field.columnName ||
            columnName == '${field.columnName}$localPathSuffix' ||
            columnName == '${field.columnName}$pathSuffix') {
          return true;
        }
      }
    }

    // 2. Exact match check
    if (recognizedExactColumnNames.contains(columnName)) {
      return true;
    }

    // 3. Suffix convention check
    for (final suffix in recognizedPathSuffixes) {
      if (columnName.endsWith(suffix)) {
        return true;
      }
    }

    return false;
  }

  /// Discovers all columns in [tableInfo] that represent asset paths.
  static List<GeneratedColumn> findAssetPathColumns({
    required String tableName,
    required TableInfo tableInfo,
  }) {
    return [
      for (final col in tableInfo.$columns)
        if (isAssetPathColumn(tableName: tableName, column: col)) col,
    ];
  }

  /// Resolves the actual database column name used to store the asset path for [field]
  /// in [tableInfo], favoring the `_local_path` suffixed companion if present.
  static String resolveStorageColumnName({
    required TableInfo tableInfo,
    required DatabaseField field,
  }) {
    final suffixed = '${field.columnName}$localPathSuffix';
    if (tableInfo.columnsByName.containsKey(suffixed)) {
      return suffixed;
    }
    return field.columnName;
  }
}
