import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/tables/presentation/table_controller.dart';
import '../../features/tables/domain/table_model.dart';
import '../../features/kitchen/presentation/kds_controller.dart';
import '../../features/kitchen/domain/ticket_model.dart';
import '../../features/orders/presentation/cart_controller.dart';
import '../../features/payments/presentation/active_bills_provider.dart';

final orderBridgeProvider = Provider<OrderBridgeService>((ref) {
  return OrderBridgeService(ref);
});

class OrderBridgeService {
  final Ref _ref;

  OrderBridgeService(this._ref);

  // 1. Waiter Kirim Order -> Meja jadi 'waitingFood', Tiket masuk KDS, & Tagihan masuk Kasir
  void submitNewOrder({
    required String tableId,
    required String tableName,
    required List<CartItem> cartItems,
  }) {
    final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // A. Ubah Status Meja -> Menunggu Makanan
    _ref.read(tableControllerProvider.notifier).updateTableStatus(
      tableId,
      TableStatus.waitingFood,
      orderId: orderId,
    );

    // B. Buat Tiket Dapur dengan atribut lengkap
    final ticketItems = cartItems
        .map((c) => TicketItemModel(
      id: 'ITEM-${DateTime.now().millisecondsSinceEpoch}-${c.menu.id}',
      name: c.menu.name,
      quantity: c.quantity,
      notes: c.notes,
    ))
        .toList();

    final newTicket = TicketModel(
      id: orderId,
      orderId: orderId,
      tableName: tableName,
      items: ticketItems,
      status: TicketStatus.received,
      station: 'DAPUR',
      createdAt: DateTime.now(),
    );

    // C. Tambah ke KDS Dapur
    _ref.read(kdsControllerProvider.notifier).addTicket(newTicket);

    // D. Tambah Tagihan ke Antrean Kasir secara Otomatis
    _ref.read(activeBillsProvider.notifier).addBillFromOrder(
      orderId: orderId,
      tableId: tableId,
      tableName: tableName,
      cartItems: cartItems,
    );
  }

  // 2. Koki Tekan "MAKANAN SIAP" -> Meja jadi 'readyToPay'
  void notifyFoodReady(String tableId) {
    _ref.read(tableControllerProvider.notifier).updateTableStatus(
      tableId,
      TableStatus.readyToPay,
    );
  }

  // 3. Kasir Selesai Pembayaran -> Meja jadi 'empty' & Tagihan dihapus dari antrean Kasir
  void notifyPaymentComplete(String tableId, String orderId) {
    // A. Kosongkan status meja
    _ref.read(tableControllerProvider.notifier).updateTableStatus(
      tableId,
      TableStatus.empty,
    );

    // B. Hapus tagihan dari daftar antrean Kasir
    _ref.read(activeBillsProvider.notifier).removeBill(orderId);
  }
}