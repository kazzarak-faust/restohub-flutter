import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../data/order_repository.dart';
import '../../tables/data/table_repository.dart';

// Stream Meja Real-Time
final tablesStreamProvider = StreamProvider<List<TablesTableData>>((ref) {
  return ref.watch(tableRepositoryProvider).watchAllTables();
});

// Stream Pesanan Dapur Real-Time untuk KDS
final kitchenOrdersStreamProvider = StreamProvider<List<OrdersTableData>>((ref) {
  return ref.watch(orderRepositoryProvider).watchKitchenOrders();
});

// Stream Item Per Tiket Pesanan
final orderItemsStreamProvider = StreamProvider.family<List<OrderItemsTableData>, String>((ref, orderId) {
  return ref.watch(orderRepositoryProvider).watchOrderItems(orderId);
});

// Stream Antrean Tagihan Kasir Real-Time
final unpaidOrdersStreamProvider = StreamProvider<List<OrdersTableData>>((ref) {
  return ref.watch(orderRepositoryProvider).watchUnpaidOrders();
});