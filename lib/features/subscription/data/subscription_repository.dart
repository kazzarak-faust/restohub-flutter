import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/plan_model.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository(ref.watch(dioClientProvider));
});

/// Daftar paket langganan (termurah dulu -> GET /plans)
final plansProvider = FutureProvider.autoDispose<List<PlanModel>>((ref) async {
  final repo = ref.watch(subscriptionRepositoryProvider);
  return repo.fetchPlans();
});

class SubscriptionRepository {
  final Dio _dio;

  SubscriptionRepository(this._dio);

  Future<List<PlanModel>> fetchPlans() async {
    try {
      final response = await _dio.get('/plans');
      final rawList = response.data['data'] as List<dynamic>? ?? const [];
      return rawList
          .whereType<Map<String, dynamic>>()
          .map(PlanModel.fromJson)
          .toList();
    } on DioException catch (e) {
      if (e.error is ApiException) throw e.error as ApiException;
      throw ApiException.fromDioException(e);
    }
  }
}
