import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project1/features/dashboard/presentation/widgets/approval_requests_sheet.dart';
import '../domain/dashboard_model.dart';
import 'dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardControllerProvider);
    final selectedOutlet = ref.watch(selectedOutletProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DASBOR PERFORMA OUTLET'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            tooltip: 'Approval Requests',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => const ApprovalRequestsSheet(),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pemilih Cabang (Switch Outlet)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lokasi Cabang:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                DropdownButton<String>(
                  value: selectedOutlet,
                  items: const [
                    DropdownMenuItem(
                      value: 'Cabang Utama (Sudirman)',
                      child: Text('Cabang Utama (Sudirman)'),
                    ),
                    DropdownMenuItem(
                      value: 'Cabang Barat (Grogol)',
                      child: Text('Cabang Barat (Grogol)'),
                    ),
                    DropdownMenuItem(
                      value: 'Semua Cabang',
                      child: Text('Semua Cabang'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(selectedOutletProvider.notifier).state = val;
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            dashboardAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (err, stack) => Center(child: Text('Error: $err')),
              data: (summary) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Grid Metrik Ringkasan Omzet
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            title: 'Omzet Hari Ini',
                            value: 'Rp ${_formatCurrency(summary.todayRevenue)}',
                            icon: Icons.monetization_on,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMetricCard(
                            title: 'Total Pesanan',
                            value: '${summary.todayOrders} Order',
                            icon: Icons.receipt_long,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildMetricCard(
                      title: 'Rata-rata Nilai Pesanan (AOV)',
                      value: 'Rp ${_formatCurrency(summary.avgOrderValue)}',
                      icon: Icons.analytics,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 24),
                    // Visualisasi Grafik Tren Penjualan 7 Hari
                    const Text(
                      'Tren Penjualan 7 Hari Terakhir',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _buildSalesChartCard(summary.salesTrend),
                    const SizedBox(height: 24),
                    // Daftar Menu Terlaris (Top Selling)
                    const Text(
                      '5 Menu Terlaris (Top Selling)',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 2,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: summary.topMenus.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final menu = summary.topMenus[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.deepOrange.shade100,
                              child: Text(
                                '#${index + 1}',
                                style: const TextStyle(
                                  color: Colors.deepOrange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(menu.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Terjual: ${menu.totalSold} porsi'),
                            trailing: Text(
                              'Rp ${_formatCurrency(menu.totalRevenue)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                Icon(icon, color: color, size: 22),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesChartCard(List<SalesTrendPoint> trend) {
    final maxAmount = trend.isEmpty ? 1.0 : trend.map((e) => e.amount).fold(0.0, (a, b) => a > b ? a : b);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 150,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: trend.map((point) {
                  final heightRatio = maxAmount > 0 ? point.amount / maxAmount : 0.0;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 24,
                        height: 110 * heightRatio,
                        decoration: BoxDecoration(
                          color: Colors.deepOrange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(point.day, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }
}