import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/table_model.dart';
import 'table_controller.dart';
import 'widgets/move_merge_table_dialog.dart';
import '../../orders/presentation/widgets/void_order_dialog.dart';
import '../../orders/presentation/qr_orders_screen.dart';

class TableGridScreen extends ConsumerStatefulWidget {
  const TableGridScreen({super.key});

  @override
  ConsumerState<TableGridScreen> createState() => _TableGridScreenState();
}

class _TableGridScreenState extends ConsumerState<TableGridScreen> {
  String _selectedArea = 'Indoor';

  Color _getStatusColor(TableStatus status) {
    switch (status) {
      case TableStatus.empty:
        return Colors.green.shade600;
      case TableStatus.occupied:
        return Colors.red.shade600;
      case TableStatus.waitingFood:
        return Colors.orange.shade700;
      case TableStatus.readyToPay:
        return Colors.blue.shade600;
    }
  }

  String _getStatusLabel(TableStatus status) {
    switch (status) {
      case TableStatus.empty:
        return 'Kosong';
      case TableStatus.occupied:
        return 'Terisi';
      case TableStatus.waitingFood:
        return 'Menunggu Makanan';
      case TableStatus.readyToPay:
        return 'Siap Bayar';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tablesAsync = ref.watch(tableControllerProvider);
    final controller = ref.read(tableControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DENAH MEJA RESTORAN'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.loadTables(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Baris Legenda Status Warna
          Container(
            color: Colors.grey.shade100,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: TableStatus.values.map((status) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 6,
                          backgroundColor: _getStatusColor(status),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _getStatusLabel(status),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Filter Tab Area Meja
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: ['Indoor', 'Outdoor', 'VIP Room'].map((area) {
                final isSelected = _selectedArea == area;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Center(child: Text(area)),
                      selected: isSelected,
                      selectedColor: Colors.deepOrange.shade100,
                      onSelected: (_) {
                        setState(() {
                          _selectedArea = area;
                        });
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Grid Kartu Meja
          Expanded(
            child: tablesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
              data: (tables) {
                final filteredTables =
                tables.where((t) => t.area == _selectedArea).toList();

                if (filteredTables.isEmpty) {
                  return const Center(child: Text('Tidak ada meja di area ini'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filteredTables.length,
                  itemBuilder: (context, index) {
                    final table = filteredTables[index];
                    return _buildTableCard(context, table);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard(BuildContext context, TableModel table) {
    final statusColor = _getStatusColor(table.status);

    return InkWell(
      onTap: () => _showTableOptionsDialog(context, table),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: statusColor, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    table.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Icon(Icons.table_restaurant, color: statusColor),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.people, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('${table.capacity} Kursi', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getStatusLabel(table.status),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTableOptionsDialog(BuildContext context, TableModel table) {
    final allTables = ref.read(tableControllerProvider).value ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${table.name} (${table.area})',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.qr_code_scanner, color: Colors.deepOrange),
                    tooltip: 'Cek Pesanan QR',
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const QrOrdersScreen()),
                      );
                    },
                  ),
                ],
              ),
              Text('Status: ${_getStatusLabel(table.status)}'),
              const Divider(height: 24),
              if (table.status == TableStatus.empty) ...[
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Buat Pesanan Baru'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    context.push(
                      '/menu',
                      extra: {
                        'tableId': table.id,
                        'tableName': table.name,
                      },
                    );
                  },
                ),
              ] else ...[
                ElevatedButton.icon(
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('Lihat / Tambah Pesanan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    context.push(
                      '/menu',
                      extra: {
                        'tableId': table.id,
                        'tableName': table.name,
                      },
                    );
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Pindah / Gabung Meja'),
                  onPressed: () async {
                    Navigator.pop(context);
                    // DIBUAT POLOS TANPA GENERIC >
                    final result = await showDialog(
                      context: context,
                      builder: (_) => MoveMergeTableDialog(
                        sourceTable: table,
                        availableTables: allTables,
                      ),
                    );

                    if (result != null && result is Map<String, dynamic> && context.mounted) {
                      final target = result['targetTable'] as TableModel;
                      final action = result['action'] as TableActionType;

                      if (action == TableActionType.move) {
                        ref
                            .read(tableControllerProvider.notifier)
                            .updateTableStatus(table.id, TableStatus.empty);
                        ref.read(tableControllerProvider.notifier).updateTableStatus(
                          target.id,
                          table.status,
                          orderId: table.currentOrderId,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Pesanan dipindah dari ${table.name} ke ${target.name}',
                            ),
                          ),
                        );
                      } else {
                        ref
                            .read(tableControllerProvider.notifier)
                            .updateTableStatus(table.id, TableStatus.empty);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${table.name} berhasil digabungkan ke ${target.name}',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  label: const Text('Void / Batal Order',
                      style: TextStyle(color: Colors.red)),
                  onPressed: () async {
                    Navigator.pop(context);
                    // DIBUAT POLOS TANPA GENERIC <bool>
                    final isVoidApproved = await showDialog(
                      context: context,
                      builder: (_) => VoidOrderDialog(
                        orderId: table.currentOrderId ?? 'ORD-001',
                        tableName: table.name,
                      ),
                    );

                    if (isVoidApproved == true && context.mounted) {
                      ref
                          .read(tableControllerProvider.notifier)
                          .updateTableStatus(table.id, TableStatus.empty);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pesanan Berhasil Dibatalkan (Void)'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}