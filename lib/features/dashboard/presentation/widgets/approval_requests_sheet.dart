import 'package:flutter/material.dart';

class ApprovalRequestModel {
  final String id;
  final String type; // Void / Diskon / Refund
  final String tableName;
  final String requestedBy;
  final String reason;
  final double amount;

  ApprovalRequestModel({
    required this.id,
    required this.type,
    required this.tableName,
    required this.requestedBy,
    required this.reason,
    required this.amount,
  });
}

class ApprovalRequestsSheet extends StatefulWidget {
  const ApprovalRequestsSheet({super.key});

  @override
  State<ApprovalRequestsSheet> createState() => _ApprovalRequestsSheetState();
}

class _ApprovalRequestsSheetState extends State<ApprovalRequestsSheet> {
  final List<ApprovalRequestModel> _requests = [
    ApprovalRequestModel(
      id: 'APR-101',
      type: 'VOID',
      tableName: 'Meja 03',
      requestedBy: 'Andi (Waiter)',
      reason: 'Pelanggan salah pilih menu',
      amount: 55000,
    ),
    ApprovalRequestModel(
      id: 'APR-102',
      type: 'DISKON 20%',
      tableName: 'Meja 08',
      requestedBy: 'Siti (Kasir)',
      reason: 'Promo Ulang Tahun Pelanggan',
      amount: 32000,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 420,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PERMINTAAN APPROVAL REMOTE',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ],
          ),
          const Divider(),
          Expanded(
            child: _requests.isEmpty
                ? const Center(child: Text('Tidak ada permintaan approval menggantung'))
                : ListView.builder(
              itemCount: _requests.length,
              itemBuilder: (context, index) {
                final item = _requests[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text('${item.type} — ${item.tableName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Oleh: ${item.requestedBy}\nAlasan: ${item.reason}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () {
                            setState(() => _requests.removeAt(index));
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.check_circle, color: Colors.green),
                          onPressed: () {
                            setState(() => _requests.removeAt(index));
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}