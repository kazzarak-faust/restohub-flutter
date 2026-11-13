import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';

final syncWorkerProvider = Provider<SyncWorker>((ref) {
  return SyncWorker(ref.read(apiClientProvider));
});

class OutboxItem {
  final String id;
  final String endpoint;
  final Map<String, dynamic> payload;
  final String idempotencyKey;

  OutboxItem({
    required this.id,
    required this.endpoint,
    required this.payload,
    required this.idempotencyKey,
  });
}

class SyncWorker {
  final ApiClient _apiClient;
  final List<OutboxItem> _outboxQueue = [];

  SyncWorker(this._apiClient);

  void enqueueAction(String endpoint, Map<String, dynamic> payload) {
    final idempotencyKey = 'IDEM-${DateTime.now().microsecondsSinceEpoch}';
    final item = OutboxItem(
      id: 'ULID-${DateTime.now().millisecondsSinceEpoch}',
      endpoint: endpoint,
      payload: payload,
      idempotencyKey: idempotencyKey,
    );
    _outboxQueue.add(item);
    debugPrint('Data disimpan ke Outbox Lokal Drift: ${item.id}');
    processOutbox();
  }

  Future<void> processOutbox() async {
    if (_outboxQueue.isEmpty) return;

    debugPrint('Memulai sinkronisasi outbox (${_outboxQueue.length} item)...');
    final itemsToSync = List<OutboxItem>.from(_outboxQueue);

    for (var item in itemsToSync) {
      try {
        await _apiClient.dio.post(
          item.endpoint,
          data: item.payload,
          options: Options(headers: {'Idempotency-Key': item.idempotencyKey}),
        );
        _outboxQueue.removeWhere((q) => q.id == item.id);
        debugPrint('Sinkronisasi sukses: ${item.id}');
      } catch (e) {
        debugPrint('Gagal mengirim item outbox ${item.id}, akan dicoba ulang.');
        break;
      }
    }
  }
}