import 'package:flutter/material.dart';
import '../../domain/table_model.dart';

enum TableActionType { move, merge }

class MoveMergeTableDialog extends StatefulWidget {
  final TableModel sourceTable;
  final List<TableModel> availableTables;

  const MoveMergeTableDialog({
    super.key,
    required this.sourceTable,
    required this.availableTables,
  });

  @override
  State<MoveMergeTableDialog> createState() => _MoveMergeTableDialogState();
}

class _MoveMergeTableDialogState extends State<MoveMergeTableDialog> {
  TableActionType _actionType = TableActionType.move;
  TableModel? _selectedTargetTable;

  @override
  Widget build(BuildContext context) {
    // Meja tujuan untuk PINDAH = Meja yang Kosong (empty)
    // Meja tujuan untuk GABUNG = Meja lain yang Terisi (occupied/waitingFood/readyToPay)
    final validTargetTables = widget.availableTables.where((t) {
      if (t.id == widget.sourceTable.id) return false;
      if (_actionType == TableActionType.move) {
        return t.status == TableStatus.empty;
      } else {
        return t.status != TableStatus.empty;
      }
    }).toList();

    return AlertDialog(
      title: Text('Kelola ${widget.sourceTable.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Aksi:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Pindah Meja')),
                    selected: _actionType == TableActionType.move,
                    onSelected: (_) {
                      setState(() {
                        _actionType = TableActionType.move;
                        _selectedTargetTable = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Gabung Meja')),
                    selected: _actionType == TableActionType.merge,
                    onSelected: (_) {
                      setState(() {
                        _actionType = TableActionType.merge;
                        _selectedTargetTable = null;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _actionType == TableActionType.move
                  ? 'Pilih Meja Tujuan (Kosong):'
                  : 'Pilih Meja yang Ditinggali (Terisi):',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<TableModel>(
              value: _selectedTargetTable,
              hint: Text(validTargetTables.isEmpty
                  ? 'Tidak ada meja memenuhi syarat'
                  : 'Pilih Meja Target'),
              items: validTargetTables.map((table) {
                return DropdownMenuItem(
                  value: table,
                  child: Text('${table.name} (${table.area})'),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedTargetTable = val);
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
          onPressed: _selectedTargetTable == null
              ? null
              : () {
            Navigator.pop(context, {
              'action': _actionType,
              'targetTable': _selectedTargetTable,
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepOrange,
            foregroundColor: Colors.white,
          ),
          child: Text(_actionType == TableActionType.move
              ? 'PROSES PINDAH'
              : 'PROSES GABUNG'),
        ),
      ],
    );
  }
}