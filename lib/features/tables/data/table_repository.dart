import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/table_model.dart';

final tableRepositoryProvider = Provider<TableRepository>((ref) {
  return TableRepository(ref.watch(databaseProvider));
});

class TableRepository {
  final AppDatabase _db;

  TableRepository(this._db);

  // Mapping data SQLite ke domain model TableModel
  Future<List<TableModel>> fetchTables() async {
    final rows = await _db.select(_db.tablesTable).get();
    return rows.map((t) {
      TableStatus status;
      switch (t.status) {
        case 'occupied':
          status = TableStatus.occupied;
          break;
        case 'waitingFood':
          status = TableStatus.waitingFood;
          break;
        case 'readyToPay':
          status = TableStatus.readyToPay;
          break;
        case 'empty':
        default:
          status = TableStatus.empty;
          break;
      }

      return TableModel(
        id: t.id,
        name: t.name,
        capacity: t.capacity,
        area: t.areaName,
        status: status,
      );
    }).toList();
  }

  Stream<List<TablesTableData>> watchAllTables() {
    return _db.select(_db.tablesTable).watch();
  }

  Future<void> updateTableStatus(String tableId, String newStatus) async {
    await (_db.update(_db.tablesTable)..where((t) => t.id.equals(tableId))).write(
      TablesTableCompanion(status: Value(newStatus)),
    );
  }
}