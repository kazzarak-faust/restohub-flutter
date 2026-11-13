import 'package:flutter/material.dart';
import '../../domain/payment_model.dart';

class SplitBillDialog extends StatefulWidget {
  final OrderBillModel bill;

  const SplitBillDialog({super.key, required this.bill});

  @override
  State<SplitBillDialog> createState() => _SplitBillDialogState();
}

class _SplitBillDialogState extends State<SplitBillDialog> {
  int _splitPersonCount = 2;
  late Map<String, int> _selectedItemQuantities;

  @override
  void initState() {
    super.initState();
    // Default 0 item terpilih untuk mode Split per Item
    _selectedItemQuantities = {
      for (var item in widget.bill.items) item.name: 0
    };
  }

  double get _splitNominalPerPerson => widget.bill.grandTotal / _splitPersonCount;

  double get _selectedItemsTotal {
    double total = 0;
    for (var item in widget.bill.items) {
      final qty = _selectedItemQuantities[item.name] ?? 0;
      total += item.price * qty;
    }
    // Tambah proporsi pajak (10%) & service (5%)
    return total * 1.15;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.call_split, color: Colors.deepOrange),
            SizedBox(width: 8),
            Text('SPLIT BILL (BAGI TAGIHAN)'),
          ],
        ),
        content: SizedBox(
          width: 450,
          height: 380,
          child: Column(
            children: [
              const TabBar(
                labelColor: Colors.deepOrange,
                unselectedLabelColor: Colors.grey,
                tabs: [
                  Tab(text: 'Bagi Rata (Nominal)'),
                  Tab(text: 'Bagi per Item'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Tab 1: Split Sama Rata Nominal
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Jumlah Orang Pembayar:'),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: _splitPersonCount > 2
                                    ? () => setState(() => _splitPersonCount--)
                                    : null,
                              ),
                              Text(
                                '$_splitPersonCount Orang',
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () =>
                                    setState(() => _splitPersonCount++),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          const Text('Tagihan per Orang:',
                              style: TextStyle(color: Colors.grey)),
                          Text(
                            'Rp ${_splitNominalPerPerson.toInt()}',
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange),
                          ),
                        ],
                      ),
                    ),
                    // Tab 2: Split per Item Dipilih
                    ListView.builder(
                      itemCount: widget.bill.items.length,
                      itemBuilder: (context, index) {
                        final item = widget.bill.items[index];
                        final currentQty = _selectedItemQuantities[item.name] ?? 0;

                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text('Max: ${item.quantity}x @ Rp ${item.price.toInt()}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 18),
                                onPressed: currentQty > 0
                                    ? () {
                                  setState(() {
                                    _selectedItemQuantities[item.name] =
                                        currentQty - 1;
                                  });
                                }
                                    : null,
                              ),
                              Text('$currentQty'),
                              IconButton(
                                icon: const Icon(Icons.add, size: 18),
                                onPressed: currentQty < item.quantity
                                    ? () {
                                  setState(() {
                                    _selectedItemQuantities[item.name] =
                                        currentQty + 1;
                                  });
                                }
                                    : null,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('BAYAR BAGIAN INI'),
          ),
        ],
      ),
    );
  }
}