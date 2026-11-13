import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_model.dart';

final selectedOutletProvider =  StateProvider<String>((ref) => 'Cabang Utama (Sudirman)');

final dashboardControllerProvider = StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardSummaryModel>>((ref) {
  final outlet = ref.watch(selectedOutletProvider);
  return DashboardNotifier(ref.read(dashboardRepositoryProvider), outlet);
});

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardSummaryModel>> {
  final DashboardRepository _repository;
  final String _outletId;

  DashboardNotifier(this._repository, this._outletId) : super(const AsyncValue.loading()) {
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    state = const AsyncValue.loading();
    try {
      final summary = await _repository.fetchSummary(_outletId);
      state = AsyncValue.data(summary);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}