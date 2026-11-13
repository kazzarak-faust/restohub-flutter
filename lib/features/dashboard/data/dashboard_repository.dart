import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/dashboard_model.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(databaseProvider));
});

class DashboardRepository {
  final AppDatabase _db;

  DashboardRepository(this._db);

  // PERBAIKAN: Tambahkan method fetchSummary untuk melayani DashboardController
  Future<DashboardSummaryModel> fetchSummary(String outletId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final payments = await (_db.select(_db.paymentsTable)
      ..where((p) => p.createdAt.isBiggerOrEqualValue(startOfDay)))
        .get();

    final double todayRevenue = payments.fold(0.0, (sum, item) => sum + item.grandTotal);
    final int todayOrders = payments.length;
    final double avgOrderValue = todayOrders > 0 ? todayRevenue / todayOrders : 0.0;

    return DashboardSummaryModel(
      selectedOutlet: outletId, // Parameter wajib ditambahkan di sini
      todayRevenue: todayRevenue,
      todayOrders: todayOrders,
      avgOrderValue: avgOrderValue,
      salesTrend: [],
      topMenus: [],
    );
  }

  Stream<double> watchTodayRevenue() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final grandTotalColumn = _db.paymentsTable.grandTotal.sum();
    final query = _db.selectOnly(_db.paymentsTable)
      ..addColumns([grandTotalColumn])
      ..where(_db.paymentsTable.createdAt.isBiggerOrEqualValue(startOfDay));

    return query.watchSingle().map((row) => row.read(grandTotalColumn) ?? 0.0);
  }
}