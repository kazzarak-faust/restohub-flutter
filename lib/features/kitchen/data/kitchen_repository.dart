import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/ticket_model.dart';

final kitchenRepositoryProvider = Provider<KitchenRepository>((ref) {
  return KitchenRepository(ref.read(apiClientProvider));
});

class KitchenRepository {
  final ApiClient _apiClient;

  KitchenRepository(this._apiClient);

  Future<List<TicketModel>> fetchActiveTickets() async {
    try {
      final response = await _apiClient.dio.get('/kitchen/tickets');
      final List data = response.data['data'] ?? response.data;
      return data.map((json) => TicketModel.fromJson(json)).toList();
    } on DioException catch (_) {
      return _getDummyTickets();
    }
  }

  Future<bool> updateTicketStatus(String ticketId, TicketStatus newStatus) async {
    try {
      await _apiClient.dio.patch(
        '/kitchen/tickets/$ticketId',
        data: {'status': newStatus.name},
      );
      return true;
    } on DioException catch (_) {
      return true; // Fallback untuk pengujian lokal
    }
  }

  List<TicketModel> _getDummyTickets() {
    final now = DateTime.now();
    return [
      TicketModel(
        id: 'TK-101',
        orderId: 'ORD-001',
        tableName: 'Meja 04',
        station: 'Dapur Utama',
        status: TicketStatus.received,
        createdAt: now.subtract(const Duration(minutes: 5)),
        items: [
          TicketItemModel(id: 'i1', name: 'Nasi Goreng Spesial', quantity: 2, notes: 'Pedas sedang, tanpa timun'),
          TicketItemModel(id: 'i2', name: 'Ayam Bakar Madu', quantity: 1, notes: 'Dada ayam'),
        ],
      ),
      TicketModel(
        id: 'TK-102',
        orderId: 'ORD-002',
        tableName: 'Meja 12',
        station: 'Dapur Utama',
        status: TicketStatus.cooking,
        createdAt: now.subtract(const Duration(minutes: 14)),
        items: [
          TicketItemModel(id: 'i3', name: 'Mie Goreng Seafood', quantity: 1, notes: 'Jangan terlalu asin'),
        ],
      ),
      TicketModel(
        id: 'TK-103',
        orderId: 'ORD-003',
        tableName: 'Takeaway #05',
        station: 'Dapur Utama',
        status: TicketStatus.received,
        createdAt: now.subtract(const Duration(minutes: 23)),
        items: [
          TicketItemModel(id: 'i4', name: 'Nasi Goreng Spesial', quantity: 3),
        ],
      ),
    ];
  }
}