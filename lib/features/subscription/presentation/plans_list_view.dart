import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exception.dart';
import '../data/subscription_repository.dart';
import '../domain/plan_model.dart';

class PlansListView extends ConsumerWidget {
  final String? activePlanCode;
  final ValueChanged<PlanModel>? onSelectPlan;

  const PlansListView({
    super.key,
    this.activePlanCode,
    this.onSelectPlan,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(plansProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(plansProvider.future),
      child: plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) {
          final msg = err is ApiException
              ? err.message
              : 'Gagal memuat daftar paket.';
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(msg, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.invalidate(plansProvider),
                child: const Text('Coba Lagi'),
              ),
            ],
          );
        },
        data: (plans) {
          if (plans.isEmpty) {
            return const Center(child: Text('Belum ada paket tersedia.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final plan = plans[index];
              final isCurrent = activePlanCode != null &&
                  activePlanCode!.toLowerCase() == plan.code.toLowerCase();

              return Card(
                elevation: isCurrent ? 3 : 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isCurrent ? Colors.deepOrange : Colors.grey.shade300,
                    width: isCurrent ? 2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            plan.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isCurrent)
                            const Chip(
                              label: Text(
                                'Aktif',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              backgroundColor: Colors.deepOrange,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        plan.formattedMonthlyPrice,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.deepOrange,
                        ),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          const Icon(Icons.restaurant_menu, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(plan.productsQuotaLabel),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.group, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(plan.usersQuotaLabel),
                        ],
                      ),
                      if (onSelectPlan != null) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isCurrent ? Colors.grey.shade400 : Colors.deepOrange,
                            ),
                            onPressed: isCurrent ? null : () => onSelectPlan!(plan),
                            child: Text(
                              isCurrent ? 'Paket Saat Ini' : 'Pilih Paket',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
