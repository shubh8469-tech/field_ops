import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Offline-first table for field technician work orders.
class WorkOrders extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get siteAddress => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get assignedTo => text()();
  DateTimeColumn get scheduledAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Outbox table for offline mutations waiting to sync to the backend/Firestore.
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get workOrderId => text().references(WorkOrders, #id)();
  TextColumn get action => text()(); // e.g., 'create', 'update_status', 'upload_evidence'
  TextColumn get payloadJson => text()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [WorkOrders, SyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Named constructor for unit tests using an in-memory database.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'fieldops_db');
  }

  /// Live stream of work orders ordered by schedule (newest first).
  Stream<List<WorkOrder>> watchAllWorkOrders() {
    return (select(workOrders)
      ..orderBy([(t) => OrderingTerm.desc(t.scheduledAt)]))
        .watch();
  }

  /// Inserts or updates a work order locally.
  Future<int> upsertWorkOrder(WorkOrdersCompanion entry) {
    return into(workOrders).insertOnConflictUpdate(entry);
  }

  /// Fetches pending outbox mutations ordered oldest-first (FIFO).
  Future<List<SyncQueueData>> getPendingSyncItems() {
    return (select(syncQueue)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  /// Enqueues an offline mutation into the SyncQueue outbox.
  Future<int> enqueueSync(SyncQueueCompanion entry) {
    return into(syncQueue).insert(entry);
  }

  /// Removes a sync item after the backend confirms receipt.
  Future<int> removeSyncItem(int id) {
    return (delete(syncQueue)..where((t) => t.id.equals(id))).go();
  }
}