import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../presentation/cart_controller.dart';
import '../../tables/data/table_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(
    ref.watch(databaseProvider),
    ref.watch(tableRepositoryProvider),
  );
});

class OrderRepository {
  final AppDatabase _db;
  final TableRepository _tableRepo;

  OrderRepository(this._db, this._tableRepo);

  // 1. Simpan Pesanan Baru dari Waiter ke SQLite
  Future<String> createOrder({
    required String tableId,
    required String tableName,
    required List<CartItem> cartItems,
    String orderType = 'DINE_IN',
  }) async {
    final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final orderNo = '#${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';

    // Jalankan dalam Transaction agar terjamin atomik (jika gagal, rollback otomatis)
    await _db.transaction(() async {
      // A. Insert ke OrdersTable
      // Pada fungsi createOrder:
      await _db.into(_db.ordersTable).insert(
        OrdersTableCompanion.insert(
          id: orderId,
          orderNo: orderNo,
          tableId: tableId,
          tableDisplayName: tableName, // PERBAIKAN: Diganti dari tableName ke tableDisplayName
          orderType: Value(orderType),
          status: const Value('PENDING'),
        ),
      );

      // B. Insert semua item ke OrderItemsTable
      for (final item in cartItems) {
        await _db.into(_db.orderItemsTable).insert(
          OrderItemsTableCompanion.insert(
            id: 'ITEM-${DateTime.now().microsecondsSinceEpoch}-${item.menu.id}',
            orderId: orderId,
            menuId: item.menu.id,
            menuName: item.menu.name,
            quantity: item.quantity,
            price: item.menu.price,
            notes: Value(item.notes),
          ),
        );
      }

      // C. Ubah status meja di SQLite menjadi 'waitingFood'
      await _tableRepo.updateTableStatus(tableId, 'waitingFood');
    });

    return orderId;
  }

  // 2. Stream Tiket Aktif untuk KDS Dapur (Pesanan yang statusnya PENDING / COOKING)
  Stream<List<OrdersTableData>> watchKitchenOrders() {
    return (_db.select(_db.ordersTable)
      ..where((o) => o.status.isIn(['PENDING', 'COOKING']))
      ..orderBy([(o) => OrderingTerm.desc(o.createdAt)]))
        .watch();
  }

  // Stream item dari satu tiket order untuk KDS
  Stream<List<OrderItemsTableData>> watchOrderItems(String orderId) {
    return (_db.select(_db.orderItemsTable)
      ..where((i) => i.orderId.equals(orderId)))
        .watch();
  }

  // 3. Update Status Pesanan di KDS (PENDING -> COOKING -> SERVED)
  Future<void> updateOrderStatus(String orderId, String newStatus, String tableId) async {
    await (_db.update(_db.ordersTable)..where((o) => o.id.equals(orderId))).write(
      OrdersTableCompanion(status: Value(newStatus)),
    );

    // Jika makanan sudah disajikan (SERVED), ubah status meja jadi 'readyToPay'
    if (newStatus == 'SERVED') {
      await _tableRepo.updateTableStatus(tableId, 'readyToPay');
    }
  }

  // 4. Stream Antrean Tagihan Aktif untuk Kasir (Pesanan yang belum dibayar)
  Stream<List<OrdersTableData>> watchUnpaidOrders() {
    return (_db.select(_db.ordersTable)
      ..where((o) => o.status.isNotIn(['PAID', 'CANCELLED']))
      ..orderBy([(o) => OrderingTerm.asc(o.createdAt)]))
        .watch();
  }

  // 5. Simpan Pembayaran Kasir & Finish Transaction
  Future<void> processPayment({
    required String orderId,
    required String tableId,
    required String paymentMethod,
    required double subtotal,
    required double tax,
    required double serviceFee,
    required double grandTotal,
    required double amountPaid,
    required double changeAmount,
  }) async {
    await _db.transaction(() async {
      // A. Insert Record Pembayaran
      await _db.into(_db.paymentsTable).insert(
        PaymentsTableCompanion.insert(
          id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
          orderId: orderId,
          method: paymentMethod,
          subtotal: subtotal,
          tax: tax,
          serviceFee: serviceFee,
          grandTotal: grandTotal,
          amountPaid: amountPaid,
          changeAmount: changeAmount,
        ),
      );

      // B. Ubah status order di SQLite menjadi 'PAID'
      await (_db.update(_db.ordersTable)..where((o) => o.id.equals(orderId))).write(
        const OrdersTableCompanion(status: Value('PAID')),
      );

      // C. Kosongkan kembali status meja (empty)
      await _tableRepo.updateTableStatus(tableId, 'empty');
    });
  }
}