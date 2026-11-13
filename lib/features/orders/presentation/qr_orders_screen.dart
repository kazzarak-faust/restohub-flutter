import 'package:flutter/material.dart';

class QrOrderModel {
  final String id;
  final String tableName;
  final String customerName;
  final List<String> items;
  final double totalAmount;
  final DateTime createdAt;

  QrOrderModel({
    required this.id,
    required this.tableName,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
  });
}

class QrOrdersScreen extends StatefulWidget {
  const QrOrdersScreen({super.key});

  @override
  State<QrOrdersScreen> createState() => _QrOrdersScreenState();
}

class _QrOrdersScreenState extends State<QrOrdersScreen> {
  // Data simulasi pesanan masuk via Scan QR pelanggan
  List<QrOrderModel> _qrOrders = [
    QrOrderModel(
      id: 'QR-901',
      tableName: 'Meja 05',
      customerName: 'Bpk. Rizky',
      items: ['2x Nasi Goreng Spesial', '2x Es Teh Manis'],
      totalAmount: 60000,
      createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
    QrOrderModel(
      id: 'QR-902',
      tableName: 'Meja 01',
      customerName: 'Ibu Anita',
      items: ['1x Ayam Bakar Madu', '1x Jus Alpukat'],
      totalAmount: 47000,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  void _acceptOrder(QrOrderModel order) {
    setState(() {
      _qrOrders.removeWhere((o) => o.id == order.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pesanan ${order.id} (${order.tableName}) Diteruskan ke Dapur!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _rejectOrder(QrOrderModel order) {
    setState(() {
      _qrOrders.removeWhere((o) => o.id == order.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pesanan ${order.id} Ditolak'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PESANAN QR PELANGGAN'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: _qrOrders.isEmpty
          ? const Center(
        child: Text(
          'Tidak ada pesanan QR baru',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _qrOrders.length,
        itemBuilder: (context, index) {
          final order = _qrOrders[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${order.tableName} (${order.customerName})',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Chip(
                        label: Text(order.id),
                        backgroundColor: Colors.amber.shade100,
                      ),
                    ],
                  ),
                  const Divider(),
                  ...order.items.map((item) => Text('• $item')),
                  const SizedBox(height: 8),
                  Text(
                    'Total: Rp ${order.totalAmount.toInt()}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => _rejectOrder(order),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red),
                        child: const Text('Tolak'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _acceptOrder(order),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Konfirmasi & Kirim KDS'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}