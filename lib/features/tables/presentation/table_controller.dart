import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/table_repository.dart';
import '../domain/table_model.dart';

final tableControllerProvider =
StateNotifierProvider<TableNotifier, AsyncValue<List<TableModel>>>((ref) {
  return TableNotifier(ref.read(tableRepositoryProvider));
});

class TableNotifier extends StateNotifier<AsyncValue<List<TableModel>>> {
  final TableRepository _repository;

  TableNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadTables();
  }

  Future<void> loadTables() async {
    state = const AsyncValue.loading();
    try {
      final tables = await _repository.fetchTables();
      state = AsyncValue.data(tables);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void updateTableStatus(String tableId, TableStatus newStatus, {String? orderId}) {
    final currentTables = state.value ?? [];
    final updatedTables = currentTables.map((t) {
      if (t.id == tableId) {
        return t.copyWith(status: newStatus, currentOrderId: orderId);
      }
      return t;
    }).toList();

    state = AsyncValue.data(updatedTables);
  }
}