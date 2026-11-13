import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/order_repository.dart';
import '../cart_controller.dart';
import '../../../../core/services/order_bridge_service.dart';
import 'package:go_router/go_router.dart';

class CartBottomSheet extends ConsumerWidget {
  final String tableId;
  final String tableName;

  const CartBottomSheet({
    super.key,
    this.tableId = 't1',
    this.tableName = 'Meja 01',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ringkasan $tableName (${cartNotifier.totalItems} item)',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: cartItems.isEmpty
                ? const Center(child: Text('Keranjang masih kosong'))
                : ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return ListTile(
                  title: Text(item.menu.name),
                  subtitle: Text(
                    'Rp ${item.menu.price.toInt()} x ${item.quantity}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: Colors.red),
                        onPressed: () =>
                            cartNotifier.removeItem(item.menu.id),
                      ),
                      Text('${item.quantity}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            color: Colors.green),
                        onPressed: () => cartNotifier.addItem(item.menu),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                'Rp ${cartNotifier.grandTotal.toInt()}',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Di dalam onPressed tombol 'Kirim ke Dapur' di CartBottomSheet:
          ElevatedButton(
            onPressed: cartItems.isEmpty
                ? null
                : () async {
              final orderRepo = ref.read(orderRepositoryProvider);

              // 1. Simpan pesanan ke SQLite & ubah status meja
              await orderRepo.createOrder(
                tableId: tableId,
                tableName: tableName,
                cartItems: cartItems,
                orderType: 'DINE_IN',
              );

              // 2. Kosongkan keranjang
              ref.read(cartProvider.notifier).clearCart();

              if (context.mounted) {
                // A. Tutup Bottom Sheet keranjang
                Navigator.of(context).pop();

                // B. Tampilkan notifikasi sukses
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pesanan $tableName berhasil dikirim ke Dapur!'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );

                // C. Kembali ke Denah Meja (aman untuk push maupun go)
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Center(
              child: Text(
                'KIRIM KE DAPUR',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          )
        ],
      ),
    );
  }
}