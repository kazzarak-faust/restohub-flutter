import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController(text: 'waiter@restohub.com');
  final _passwordController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final user = await ref.read(authControllerProvider.notifier).login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (user != null && mounted) {
      context.go('/home');
    }
  }

  Future<void> _handleQuickRoleLogin(String role) async {
    final user = await ref.read(authControllerProvider.notifier).loginAsRole(role);
    if (user != null && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.restaurant_menu, size: 80, color: Colors.deepOrange),
                const SizedBox(height: 12),
                const Text(
                  'RestoHub Mobile',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                ),
                const SizedBox(height: 4),
                const Text('Sistem POS Restoran Terintegrasi', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 32),

                // Form Login Manual
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('LOGIN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.go('/register'),
                  child: const Text('Belum Punya Akun? Daftar Baru'),
                ),

                const SizedBox(height: 28),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('LOGIN CEPAT PER PERAN (DEMO)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),

                // Tombol Pilihan Peran
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.person, color: Colors.white, size: 16),
                      label: const Text('Waiter / Pelayan', style: TextStyle(color: Colors.white)),
                      backgroundColor: Colors.orange.shade700,
                      onPressed: () => _handleQuickRoleLogin('waiter'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.soup_kitchen, color: Colors.white, size: 16),
                      label: const Text('Koki / Dapur', style: TextStyle(color: Colors.white)),
                      backgroundColor: Colors.black87,
                      onPressed: () => _handleQuickRoleLogin('koki'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.point_of_sale, color: Colors.white, size: 16),
                      label: const Text('Kasir', style: TextStyle(color: Colors.white)),
                      backgroundColor: Colors.green.shade700,
                      onPressed: () => _handleQuickRoleLogin('kasir'),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.dashboard, color: Colors.white, size: 16),
                      label: const Text('Owner / Manager', style: TextStyle(color: Colors.white)),
                      backgroundColor: Colors.purple.shade700,
                      onPressed: () => _handleQuickRoleLogin('owner'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}