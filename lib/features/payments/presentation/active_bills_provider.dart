import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../domain/payment_model.dart';
import '../../orders/presentation/cart_controller.dart';

final activeBillsProvider =
StateNotifierProvider<ActiveBillsNotifier, List<OrderBillModel>>((ref) {
  return ActiveBillsNotifier();
});

class ActiveBillsNotifier extends StateNotifier<List<OrderBillModel>> {
  ActiveBillsNotifier()
      : super([
    // Data bawaan awal (Initial Mock Data untuk pengujian demo)
    OrderBillModel(
      orderId: 'ORD-101',
      tableName: 'Meja 02',
      items: [
        OrderBillItem(name: 'Nasi Goreng Spesial', quantity: 2, price: 35000),
        OrderBillItem(name: 'Es Teh Manis', quantity: 2, price: 5000),
      ],
    ),
    OrderBillModel(
      orderId: 'ORD-102',
      tableName: 'Meja 04',
      items: [
        OrderBillItem(name: 'Ayam Bakar Madu', quantity: 1, price: 42000),
        OrderBillItem(name: 'Jus Alpukat', quantity: 1, price: 15000),
      ],
    ),
  ]);

  // Menambahkan tagihan baru saat Waiter membuat pesanan
  void addBillFromOrder({
    required String orderId,
    required String tableId,
    required String tableName,
    required List<CartItem> cartItems,
  }) {
    final billItems = cartItems
        .map((c) => OrderBillItem(
      name: c.menu.name,
      quantity: c.quantity,
      price: c.menu.price,
    ))
        .toList();

    // Model akan menghitung subtotal, tax, service, dan grandTotal secara otomatis
    final newBill = OrderBillModel(
      orderId: orderId,
      tableName: tableName,
      items: billItems,
    );

    // Jika meja yang sama order lagi (tambah pesanan), perbarui tagihannya
    final existingIndex = state.indexWhere((b) => b.tableName == tableName);
    if (existingIndex != -1) {
      final updatedList = List<OrderBillModel>.from(state);
      updatedList[existingIndex] = newBill;
      state = updatedList;
    } else {
      state = [...state, newBill];
    }
  }

  // Menghapus tagihan dari antrean Kasir setelah transaksi selesai dibayar
  void removeBill(String orderId) {
    state = state.where((b) => b.orderId != orderId).toList();
  }
}