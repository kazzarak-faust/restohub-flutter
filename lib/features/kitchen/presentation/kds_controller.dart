import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/kitchen_repository.dart';
import '../domain/ticket_model.dart';

final kdsControllerProvider =
StateNotifierProvider<KdsNotifier, AsyncValue<List<TicketModel>>>((ref) {
  return KdsNotifier(ref.read(kitchenRepositoryProvider));
});

class KdsNotifier extends StateNotifier<AsyncValue<List<TicketModel>>> {
  final KitchenRepository _repository;

  KdsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadTickets();
  }

  Future<void> loadTickets() async {
    state = const AsyncValue.loading();
    try {
      final tickets = await _repository.fetchActiveTickets();
      state = AsyncValue.data(tickets);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void addTicket(TicketModel newTicket) {
    final currentTickets = state.value ?? [];
    state = AsyncValue.data([newTicket, ...currentTickets]);
    HapticFeedback.heavyImpact(); // Efek getar notifikasi tiket baru
  }

  Future<void> updateStatus(String ticketId, TicketStatus nextStatus) async {
    // Pemicu Haptic Feedback (Getar Perangkat Dapur)
    HapticFeedback.mediumImpact();

    final currentTickets = state.value ?? [];
    final updatedTickets = currentTickets.map((t) {
      if (t.id == ticketId) {
        return t.copyWith(status: nextStatus);
      }
      return t;
    }).toList();

    state = AsyncValue.data(updatedTickets);
    await _repository.updateTicketStatus(ticketId, nextStatus);
  }

  void triggerNewTicketAlert() {
    // Dipanggil saat ada pesanan WebSocket / FCM baru masuk
    HapticFeedback.heavyImpact();
  }
}