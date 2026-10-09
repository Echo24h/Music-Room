/// Categorizes the memory and wire size of database fields to govern batch chunking.');
enum PayloadWeight {
  /// Primitives: integers, booleans, short strings (e.g. bpm, genre, count).
  /// Batch limit: ~200-500 items.
  scalar(costUnits: 1, maxBatchSize: 200),

  /// Medium payloads: serialized lists, JSON metadata, summary text.
  /// Batch limit: ~50 items.
  composite(costUnits: 4, maxBatchSize: 50),

  /// Heavy binary/blobs: Base64 images, waveform data, full-text lyrics.
  /// Batch limit: ~5-10 items. Bypasses regular scalar batch pools.
  heavyBlob(costUnits: 20, maxBatchSize: 10);

  final int costUnits;
  final int maxBatchSize;
  const PayloadWeight({required this.costUnits, required this.maxBatchSize});
}

/// Common contract implemented by every generated table field enum.');
abstract interface class DatabaseField {
  /// The SQLite table name.
  String get tableName;

  /// The raw column identifier in SQLite.
  String get columnName;

  /// The payload weight of the column.
  PayloadWeight get weight;
}

/// Row-level hydration lifecycle status in SQLite.
enum HydrationStatus {
  pending, // 0: Awaiting fetch
  inProgress, // 1: In active batch
  done, // 2: Fetched and written
  failed, // 3: Network/deserialization failure
}

/// Execution priority for SQLite queue scheduling.
enum HydrationMode {
  immediate, // 0: Foreground UI waiting (preempts queue)
  background, // 1: Opportunistic idle backfill
}

/// Defines the execution timing for hydrating missing SQLite fields from the remote patch API.
enum PatchFetchMode {
  /// The parent route/screen aggregates this field and requests it
  /// immediately when the route mounts (e.g. list viewports, summaries).
  atScreenMount,

  /// Excluded from screen-level bulk fetches. The patch request is deferred
  /// until this specific widget mounts into the render tree (e.g. modal sheets, drawers, tabs).
  deferredOnViewMount,
}

/// Declares the exact database columns this component reads, paired with its patch fetch mode.
class RequireDatabaseFields {
  final Set<DatabaseField> fields;
  final PatchFetchMode mode;

  const RequireDatabaseFields(
    this.fields, {
    this.mode = PatchFetchMode.atScreenMount,
  });
}

class HydratedRoute {
  const HydratedRoute();
}
