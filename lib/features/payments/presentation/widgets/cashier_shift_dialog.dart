import 'package:flutter/material.dart';

class CashierShiftDialog extends StatefulWidget {
  final bool isShiftActive;
  final double initialCash;
  final double totalSystemSales;

  const CashierShiftDialog({
    super.key,
    required this.isShiftActive,
    this.initialCash = 500000,
    this.totalSystemSales = 1850000,
  });

  @override
  State<CashierShiftDialog> createState() => _CashierShiftDialogState();
}

class _CashierShiftDialogState extends State<CashierShiftDialog> {
  final _initialCashController = TextEditingController(text: '500000');
  final _actualCashController = TextEditingController();
  double _actualCashInDrawer = 0.0;

  @override
  void dispose() {
    _initialCashController.dispose();
    _actualCashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expectedTotalCash = widget.initialCash + widget.totalSystemSales;
    final variance = _actualCashInDrawer - expectedTotalCash;

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            widget.isShiftActive ? Icons.lock_clock : Icons.play_circle_fill,
            color: widget.isShiftActive ? Colors.red : Colors.green,
          ),
          const SizedBox(width: 8),
          Text(widget.isShiftActive ? 'TUTUP SHIFT KASIR' : 'BUKA SHIFT KASIR'),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: widget.isShiftActive
              ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildShiftRow('Modal Awal Kas:', widget.initialCash),
              _buildShiftRow('Total Penjualan Tunai System:', widget.totalSystemSales),
              const Divider(),
              _buildShiftRow('Ekspektasi Total Kas di Laci:', expectedTotalCash, isBold: true),
              const SizedBox(height: 16),
              TextField(
                controller: _actualCashController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Uang Fisik Dihitung di Laci (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  setState(() {
                    _actualCashInDrawer = double.tryParse(val) ?? 0.0;
                  });
                },
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: variance == 0
                      ? Colors.green.shade50
                      : (variance > 0 ? Colors.blue.shade50 : Colors.red.shade50),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      variance == 0
                          ? 'Status: PASS (Sesuai)'
                          : (variance > 0 ? 'SELISIH LEBIH:' : 'SELISIH KURANG:'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Rp ${variance.abs().toInt()}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: variance == 0
                            ? Colors.green
                            : (variance > 0 ? Colors.blue : Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
              : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Masukkan Jumlah Modal Awal Kas Laci:'),
              const SizedBox(height: 12),
              TextField(
                controller: _initialCashController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Modal Awal Kas (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.isShiftActive ? Colors.red : Colors.green,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: Text(widget.isShiftActive ? 'SIMPAN & TUTUP SHIFT' : 'MULAII SHIFT'),
        ),
      ],
    );
  }

  Widget _buildShiftRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isBold ? Colors.black : Colors.grey)),
          Text(
            'Rp ${amount.toInt()}',
            style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}