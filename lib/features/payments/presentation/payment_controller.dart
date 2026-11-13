import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/payment_repository.dart';
import '../domain/payment_model.dart';

final paymentControllerProvider =
StateNotifierProvider<PaymentNotifier, AsyncValue<PaymentResultModel?>>((ref) {
  return PaymentNotifier(ref.read(paymentRepositoryProvider));
});

class PaymentNotifier extends StateNotifier<AsyncValue<PaymentResultModel?>> {
  final PaymentRepository _repository;

  PaymentNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<PaymentResultModel?> submitPayment({
    required String orderId,
    required PaymentMethod method,
    required double grandTotal,
    required double amountPaid,
  }) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.processPayment(
        orderId: orderId,
        method: method,
        grandTotal: grandTotal,
        amountPaid: amountPaid,
      );
      state = AsyncValue.data(result);
      return result;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }
}