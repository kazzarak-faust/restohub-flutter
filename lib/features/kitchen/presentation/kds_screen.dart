import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/presentation/order_providers.dart';

class KdsScreen extends ConsumerWidget {
  const KdsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kitchenOrdersAsync = ref.watch(kitchenOrdersStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Dark Mode Dapur
      appBar: AppBar(
        title: const Text('KITCHEN DISPLAY SYSTEM (KDS)'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: kitchenOrdersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'TIDAK ADA TIKET MASAKAN AKTIF',
                style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 320,
              mainAxisExtent: 380,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _KitchenTicketCard(order: orders[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.amber)),
        error: (err, stack) => Center(child: Text('Error SQLite: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }
}

class _KitchenTicketCard extends ConsumerWidget {
  final OrdersTableData order;

  const _KitchenTicketCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(orderItemsStreamProvider(order.id));
    final isCooking = order.status == 'COOKING';

    return Card(
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCooking ? Colors.amber : Colors.green,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Tiket
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Baris 82: Ubah order.tableName menjadi order.tableDisplayName
                Text(
                  order.tableDisplayName,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(order.orderNo, style: const TextStyle(fontSize: 10, color: Colors.white)),
                  backgroundColor: isCooking ? Colors.amber.shade900 : Colors.green.shade900,
                ),
              ],
            ),
            Text(
              'Status: ${order.status}',
              style: TextStyle(color: isCooking ? Colors.amber : Colors.green, fontSize: 12),
            ),
            const Divider(color: Colors.white24),

            // Daftar Item Makanan dari SQLite
            Expanded(
              child: itemsAsync.when(
                data: (items) => ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${item.quantity}x ${item.menuName}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          if (item.notes != null && item.notes!.isNotEmpty)
                            Text('  * ${item.notes}', style: const TextStyle(color: Colors.amberAccent, fontSize: 11)),
                        ],
                      ),
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Text('Gagal memuat item', style: TextStyle(color: Colors.red)),
              ),
            ),
            const Divider(color: Colors.white24),

            // Tombol Aksi Koki (Update State ke SQLite)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCooking ? Colors.green : Colors.amber.shade800,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final nextStatus = isCooking ? 'SERVED' : 'COOKING';
                  await ref.read(orderRepositoryProvider).updateOrderStatus(
                    order.id,
                    nextStatus,
                    order.tableId,
                  );
                },
                child: Text(isCooking ? 'MAKANAN SIAP (SERVED)' : 'MULAI MASAK'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}