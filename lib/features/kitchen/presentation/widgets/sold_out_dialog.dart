import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../orders/data/menu_repository.dart';
import '../../../orders/domain/menu_model.dart';

class SoldOutDialog extends ConsumerStatefulWidget {
  const SoldOutDialog({super.key});

  @override
  ConsumerState<SoldOutDialog> createState() => _SoldOutDialogState();
}

class _SoldOutDialogState extends ConsumerState<SoldOutDialog> {
  late List<MenuModel> _localMenuList;

  @override
  void initState() {
    super.initState();
    final menuAsync = ref.read(menuListProvider);
    _localMenuList = List.from(menuAsync.value ?? []);
  }

  void _toggleAvailability(int index) {
    setState(() {
      final current = _localMenuList[index];
      _localMenuList[index] = MenuModel(
        id: current.id,
        name: current.name,
        price: current.price,
        category: current.category,
        isAvailable: !current.isAvailable,
        imageUrl: current.imageUrl,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: const Row(
        children: [
          Icon(Icons.no_meals, color: Colors.amber),
          SizedBox(width: 10),
          Text(
            'KELOLA MENU HABIS (SOLD OUT)',
            style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 350,
        child: _localMenuList.isEmpty
            ? const Center(child: Text('Tidak ada menu ditemukan', style: TextStyle(color: Colors.grey)))
            : ListView.separated(
          itemCount: _localMenuList.length,
          separatorBuilder: (_, __) => const Divider(color: Colors.white24),
          itemBuilder: (context, index) {
            final menu = _localMenuList[index];
            return SwitchListTile(
              activeColor: Colors.green,
              inactiveThumbColor: Colors.red,
              title: Text(
                menu.name,
                style: TextStyle(
                  color: menu.isAvailable ? Colors.white : Colors.red.shade300,
                  fontWeight: FontWeight.bold,
                  decoration: menu.isAvailable ? null : TextDecoration.lineThrough,
                ),
              ),
              subtitle: Text(
                menu.isAvailable ? 'Tersedia' : 'HABIS (Sold Out)',
                style: TextStyle(
                  color: menu.isAvailable ? Colors.grey : Colors.redAccent,
                  fontSize: 12,
                ),
              ),
              value: menu.isAvailable,
              onChanged: (_) => _toggleAvailability(index),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber.shade800,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            // Invalidate provider agar Riverpod memicu re-fetch/refresh data katalog menu
            ref.invalidate(menuListProvider);
            Navigator.pop(context, true);
          },
          child: const Text('SIMPAN PERUBAHAN'),
        ),
      ],
    );
  }
}