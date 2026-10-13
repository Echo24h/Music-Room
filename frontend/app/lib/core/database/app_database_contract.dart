// ignore_for_file: avoid_dynamic_calls

part of 'database.dart';

// ============================================================================
// COMPOSITE DRIFT APP DATABASE CONTRACT
// ============================================================================

abstract interface class AppDatabaseContract<T extends AppDatabaseContract<T>>
    implements
        ChihuahuaOfflineStorage<T>,
        UserDatabaseContract,
        EventDatabaseContract,
        PlaylistDatabaseContract
{}