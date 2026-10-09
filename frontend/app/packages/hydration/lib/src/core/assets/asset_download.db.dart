import '../../annotations/hydration_annotation.dart';
import '../../contracts/_contracts.dart';

/// DAO adapter delegating asset hydration operations to an [IAssetHydrationDao] implementation.
class AssetHydrationDao implements IAssetHydrationDao {
  final IAssetHydrationDao _dao;

  AssetHydrationDao(this._dao);

  @override
  Future<String?> fetchCurrentLocalPath({
    required String table,
    required String recordId,
    required DatabaseField field,
  }) =>
      _dao.fetchCurrentLocalPath(
        table: table,
        recordId: recordId,
        field: field,
      );

  @override
  Future<void> commitAssetHydration({
    required String table,
    required String recordId,
    required DatabaseField field,
    required String relativePath,
  }) =>
      _dao.commitAssetHydration(
        table: table,
        recordId: recordId,
        field: field,
        relativePath: relativePath,
      );

  @override
  Future<void> markQueueCompleted({
    required String table,
    required String recordId,
    required String fieldName,
  }) =>
      _dao.markQueueCompleted(
        table: table,
        recordId: recordId,
        fieldName: fieldName,
      );

  @override
  Future<void> clearAssetPointer({required String relativePath}) =>
      _dao.clearAssetPointer(relativePath: relativePath);

  @override
  Future<Set<String>> fetchAllActiveAssetPaths() =>
      _dao.fetchAllActiveAssetPaths();
}