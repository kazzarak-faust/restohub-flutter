import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/presentation/order_providers.dart';
import 'widgets/cashier_shift_dialog.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  OrdersTableData? _selectedOrder;
  String _selectedMethod = 'CASH';
  final TextEditingController _cashController = TextEditingController();

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Membaca antrean tagihan aktif langsung dari SQLite secara reaktif
    final unpaidOrdersAsync = ref.watch(unpaidOrdersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KASIR — PEMBAYARAN (SQLITE)'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.point_of_sale),
            tooltip: 'Shift Kasir',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const CashierShiftDialog(isShiftActive: true),
              );
            },
          ),
        ],
      ),
      body: unpaidOrdersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
                  SizedBox(height: 16),
                  Text(
                    'TIDAK ADA TAGIHAN AKTIF',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    'Semua meja telah melunasi pembayaran',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Jaga agar pesanan yang dipilih tetap sinkron dengan data SQLite
          if (_selectedOrder != null && !orders.any((o) => o.id == _selectedOrder!.id)) {
            _selectedOrder = null;
          }
          _selectedOrder ??= orders.first;

          return Column(
            children: [
              // SECTION 1: Selector Daftar Tagihan Aktif dari SQLite
              Container(
                color: Colors.grey.shade100,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DAFTAR TAGIHAN AKTIF (${orders.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                        const Text(
                          'Pilih Meja untuk Membayar',
                          style: TextStyle(fontSize: 12, color: Colors.deepOrange),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final isSelected = _selectedOrder?.id == order.id;

                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(
                                '${order.tableDisplayName} (${order.orderNo})',
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? Colors.white : Colors.black,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: Colors.deepOrange,
                              backgroundColor: Colors.white,
                              onSelected: (_) {
                                setState(() {
                                  _selectedOrder = order;
                                  _cashController.clear();
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // SECTION 2: Detail Tagihan Yang Dipilih & Form Pembayaran (SQLite)
              if (_selectedOrder != null)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 600;
                      return _OrderPaymentDetailView(
                        order: _selectedOrder!,
                        cashController: _cashController,
                        selectedMethod: _selectedMethod,
                        onMethodChanged: (method) => setState(() => _selectedMethod = method),
                        isWide: isWide,
                        onPaymentSuccess: () {
                          setState(() {
                            _selectedOrder = null;
                            _cashController.clear();
                          });
                        },
                      );
                    },
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
        error: (err, _) => Center(child: Text('Error SQLite: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }
}

class _OrderPaymentDetailView extends ConsumerWidget {
  final OrdersTableData order;
  final TextEditingController cashController;
  final String selectedMethod;
  final ValueChanged<String> onMethodChanged;
  final bool isWide;
  final VoidCallback onPaymentSuccess;

  const _OrderPaymentDetailView({
    required this.order,
    required this.cashController,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.isWide,
    required this.onPaymentSuccess,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Membaca item spesifik dari tabel orderItemsTable SQLite
    final itemsAsync = ref.watch(orderItemsStreamProvider(order.id));

    return itemsAsync.when(
      data: (items) {
        final subtotal = items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
        final tax = subtotal * 0.10;
        final serviceFee = subtotal * 0.05;
        final grandTotal = subtotal + tax + serviceFee;
        final paidAmount = double.tryParse(cashController.text) ?? 0.0;
        final change = paidAmount - grandTotal;

        final summaryWidget = Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.tableDisplayName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Chip(
                      label: Text(order.orderNo),
                      backgroundColor: Colors.deepOrange.shade50,
                    ),
                  ],
                ),
                const Divider(),
                ...items.map(
                      (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${item.menuName} x${item.quantity}'),
                        // PERBAIKAN: Sintaks perkalian (item.price * item.quantity)
                        Text('Rp ${(item.price * item.quantity).toInt()}'),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                _buildCostRow('Subtotal', subtotal),
                _buildCostRow('Pajak (10%)', tax),
                _buildCostRow('Service (5%)', serviceFee),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('GRAND TOTAL', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(
                      'Rp ${grandTotal.toInt()}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        final formWidget = Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: ['CASH', 'QRIS', 'EDC'].map((method) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.0),
                        child: ChoiceChip(
                          label: Text(method, style: const TextStyle(fontSize: 11)),
                          selected: selectedMethod == method,
                          onSelected: (_) => onMethodChanged(method),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                if (selectedMethod == 'CASH') ...[
                  TextField(
                    controller: cashController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Uang Diterima (Rp)',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Kembalian:'),
                      Text(
                        'Rp ${change < 0 ? 0 : change.toInt()}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: change >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: (selectedMethod == 'CASH' && paidAmount < grandTotal)
                      ? null
                      : () async {
                    // Simpan transaksi pembayaran langsung ke SQLite Drift
                    await ref.read(orderRepositoryProvider).processPayment(
                      orderId: order.id,
                      tableId: order.tableId,
                      paymentMethod: selectedMethod,
                      subtotal: subtotal,
                      tax: tax,
                      serviceFee: serviceFee,
                      grandTotal: grandTotal,
                      amountPaid: selectedMethod == 'CASH' ? paidAmount : grandTotal,
                      changeAmount: selectedMethod == 'CASH' ? (change < 0 ? 0 : change) : 0.0,
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Pembayaran ${order.tableDisplayName} Berhasil & Tersimpan di SQLite!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      onPaymentSuccess();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Center(
                    child: Text(
                      'PROSES BAYAR & CETAK STRUK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        return isWide
            ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SingleChildScrollView(child: summaryWidget)),
            Expanded(child: SingleChildScrollView(child: formWidget)),
          ],
        )
            : ListView(
          children: [
            summaryWidget,
            formWidget,
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error SQLite: $err')),
    );
  }

  Widget _buildCostRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text('Rp ${amount.toInt()}'),
        ],
      ),
    );
  }
}