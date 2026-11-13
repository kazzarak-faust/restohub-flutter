import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

final shiftRepositoryProvider = Provider<ShiftRepository>((ref) {
  return ShiftRepository(ref.watch(databaseProvider));
});

class ShiftRepository {
  final AppDatabase _db;

  ShiftRepository(this._db);

  // 1. Cek Shift Aktif saat ini
  Future<CashierShiftsTableData?> getActiveShift() async {
    return (_db.select(_db.cashierShiftsTable)
      ..where((s) => s.status.equals('OPEN'))
      ..limit(1))
        .getSingleOrNull();
  }

  // 2. Buka Shift Kasir Baru (Input Modal Kas Awal)
  Future<void> openShift(double startCash, String userId, String userName) async {
    await _db.into(_db.cashierShiftsTable).insert(
      CashierShiftsTableCompanion.insert(
        id: 'SHIFT-${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        userName: userName,
        startCash: startCash,
        status: const Value('OPEN'),
      ),
    );
  }

  // 3. Tutup Shift Kasir (Hitung Selisih Kas)
  Future<void> closeShift(String shiftId, double actualEndCash, double expectedCash) async {
    await (_db.update(_db.cashierShiftsTable)..where((s) => s.id.equals(shiftId))).write(
      CashierShiftsTableCompanion(
        endCash: Value(actualEndCash),
        expectedCash: Value(expectedCash),
        closedAt: Value(DateTime.now()),
        status: const Value('CLOSED'),
      ),
    );
  }
}