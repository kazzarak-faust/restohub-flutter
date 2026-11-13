// lib/features/home/main_navigation_shell.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/presentation/auth_controller.dart';
import '../orders/presentation/menu_catalog_screen.dart';
import '../tables/presentation/table_grid_screen.dart';
import '../kitchen/presentation/kds_screen.dart';
import '../payments/presentation/payment_screen.dart';
import '../dashboard/presentation/dashboard_screen.dart';
import '../attendance/presentation/clock_in_screen.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell({super.key});

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  late int _currentIndex;

  final List<Widget> _screens = const [
    MenuCatalogScreen(),  // Index 0
    TableGridScreen(),    // Index 1
    KdsScreen(),          // Index 2
    PaymentScreen(),      // Index 3
    DashboardScreen(),    // Index 4
    ClockInScreen(),      // Index 5
  ];

  @override
  void initState() {
    super.initState();
    // Ambil role pengguna yang aktif saat ini dan arahkan ke tab masing-masing
    final currentUser = ref.read(authControllerProvider).value;
    _currentIndex = _getInitialIndexByRole(currentUser?.role);
  }

  int _getInitialIndexByRole(String? role) {
    switch (role?.toLowerCase().trim()) {
      case 'waiter':
        return 1; // Langsung ke Denah Meja (TableGridScreen)
      case 'koki':
        return 2; // Langsung ke KDS Dapur (KdsScreen)
      case 'kasir':
        return 3; // Langsung ke Kasir / Pembayaran (PaymentScreen)
      case 'owner':
        return 4; // Langsung ke Dasbor Analytics (DashboardScreen)
      default:
        return 0; // Fallback ke Katalog Menu
    }
  }

  void _showRoleSwitcherSheet(BuildContext context) {
    final currentUser = ref.read(authControllerProvider).value;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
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
                  const Row(
                    children: [
                      Icon(Icons.swap_calls, color: Colors.deepOrange),
                      SizedBox(width: 8),
                      Text(
                        'PINDAH MODUL / LOGOUT',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  if (currentUser != null)
                    Chip(
                      label: Text(
                        '${currentUser.name} (${currentUser.role.toUpperCase()})',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      backgroundColor: Colors.deepOrange.shade50,
                    ),
                ],
              ),
              const Divider(height: 20),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.restaurant, color: Colors.white)),
                title: const Text('Modul Waiter (Menu & Cart)'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 0);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.table_bar, color: Colors.white)),
                title: const Text('Modul Waiter (Denah Meja)'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 1);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.black, child: Icon(Icons.soup_kitchen, color: Colors.white)),
                title: const Text('Modul Koki (KDS Dapur)'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 2);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.point_of_sale, color: Colors.white)),
                title: const Text('Modul Kasir (Pembayaran)'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 3);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.purple, child: Icon(Icons.dashboard, color: Colors.white)),
                title: const Text('Modul Owner (Dashboard Analytics)'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 4);
                },
              ),
              const Divider(),
              ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('LOGOUT SEKARANG'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  Navigator.pop(context);
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRoleSwitcherSheet(context),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.swap_horiz, color: Colors.white),
        label: const Text('Ganti Modul', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepOrange,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.table_restaurant), label: 'Meja'),
          BottomNavigationBarItem(icon: Icon(Icons.soup_kitchen), label: 'Dapur'),
          BottomNavigationBarItem(icon: Icon(Icons.point_of_sale), label: 'Kasir'),
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dasbor'),
          BottomNavigationBarItem(icon: Icon(Icons.fingerprint), label: 'Absen'),
        ],
      ),
    );
  }
}