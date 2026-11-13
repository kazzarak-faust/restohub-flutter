import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/app_database.dart';
import '../data/menu_repository.dart';
import '../domain/menu_model.dart';
import 'order_providers.dart'; // Import tablesStreamProvider
import 'cart_controller.dart';
import 'widgets/cart_bottom_sheet.dart';

class MenuCatalogScreen extends ConsumerStatefulWidget {
  final String selectedTableId;
  final String selectedTableName;

  const MenuCatalogScreen({
    super.key,
    this.selectedTableId = 't1',
    this.selectedTableName = 'Meja 01',
  });

  @override
  ConsumerState<MenuCatalogScreen> createState() => _MenuCatalogScreenState();
}

class _MenuCatalogScreenState extends ConsumerState<MenuCatalogScreen> {
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  // State Meja Aktif (Dapat berubah via Dropdown AppBar)
  String? _activeTableId;
  String? _activeTableName;

  @override
  void initState() {
    super.initState();
    _activeTableId = widget.selectedTableId;
    _activeTableName = widget.selectedTableName;
  }

  @override
  Widget build(BuildContext context) {
    // Membaca ekstra parameter dari GoRouter (dikirim saat tap dari TableGridScreen)
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final navTableId = extra?['tableId'] as String? ?? _activeTableId ?? widget.selectedTableId;
    final navTableName = extra?['tableName'] as String? ?? _activeTableName ?? widget.selectedTableName;

    _activeTableId ??= navTableId;
    _activeTableName ??= navTableName;

    final tablesAsync = ref.watch(tablesStreamProvider);
    final menuAsync = ref.watch(menuListProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final cartItems = ref.watch(cartProvider);

    final isStandaloneMenu =
        GoRouterState.of(context).matchedLocation == '/menu' || context.canPop();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        // Tombol kembali eksplisit saat dibuka dari Denah Meja
        leading: isStandaloneMenu
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali ke Denah Meja',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        )
            : null,
        title: tablesAsync.when(
          data: (tables) {
            if (tables.isEmpty) {
              return Text('Katalog Menu — $_activeTableName');
            }

            // Pastikan _activeTableId valid di daftar meja SQLite
            final exists = tables.any((t) => t.id == _activeTableId);
            if (!exists && tables.isNotEmpty) {
              _activeTableId = tables.first.id;
              _activeTableName = tables.first.name;
            }

            return DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _activeTableId,
                dropdownColor: Colors.deepOrange.shade800,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                items: tables.map((TablesTableData table) {
                  return DropdownMenuItem<String>(
                    value: table.id,
                    child: Text('Katalog — ${table.name}'),
                  );
                }).toList(),
                onChanged: (newTableId) {
                  if (newTableId != null) {
                    final selected = tables.firstWhere((t) => t.id == newTableId);
                    setState(() {
                      _activeTableId = selected.id;
                      _activeTableName = selected.name;
                    });
                  }
                },
              ),
            );
          },
          loading: () => Text('Katalog Menu — $_activeTableName'),
          error: (_, __) => Text('Katalog Menu — $_activeTableName'),
        ),
      ),
      body: Column(
        children: [
          // Baris Pencarian
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari nama menu...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          // Filter Kategori
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: ['Semua', 'Makanan', 'Minuman'].map((category) {
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: Colors.deepOrange.shade100,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Grid Katalog Menu
          Expanded(
            child: menuAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
              data: (menuList) {
                final filteredList = menuList.where((menu) {
                  final matchesCategory =
                      _selectedCategory == 'Semua' || menu.category == _selectedCategory;
                  final matchesSearch = menu.name.toLowerCase().contains(_searchQuery);
                  return matchesCategory && matchesSearch;
                }).toList();

                if (filteredList.isEmpty) {
                  return const Center(child: Text('Tidak ada menu ditemukan'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final menu = filteredList[index];
                    return _buildMenuCard(menu, cartNotifier);
                  },
                );
              },
            ),
          ),
        ],
      ),
      // Bilah Ringkasan Keranjang Melayang di Bawah
      bottomNavigationBar: cartItems.isNotEmpty
          ? Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, -2)),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (context) => CartBottomSheet(
                tableId: _activeTableId ?? 't1',
                tableName: _activeTableName ?? 'Meja 01',
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepOrange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${cartNotifier.totalItems} Item Ditambahkan'),
              Text('Lihat Pesanan (Rp ${cartNotifier.grandTotal.toInt()})'),
            ],
          ),
        ),
      )
          : null,
    );
  }

  Widget _buildMenuCard(MenuModel menu, CartNotifier cartNotifier) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Icon(
                    menu.category == 'Makanan' ? Icons.restaurant : Icons.local_bar,
                    size: 40,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              menu.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Rp ${menu.price.toInt()}',
              style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: menu.isAvailable
                  ? ElevatedButton(
                onPressed: () => cartNotifier.addItem(menu),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('+ Tambah'),
              )
                  : Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'HABIS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}