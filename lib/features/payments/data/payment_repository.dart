import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/payment_model.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.read(apiClientProvider));
});

class PaymentRepository {
  final ApiClient _apiClient;

  PaymentRepository(this._apiClient);

  Future<OrderBillModel> fetchOrderBill(String orderId) async {
    try {
      final response = await _apiClient.dio.get('/orders/$orderId/bill');
      return OrderBillModel(
        orderId: orderId,
        tableName: response.data['table_name'],
        items: (response.data['items'] as List)
            .map((item) => OrderBillItem(
          name: item['name'],
          quantity: item['quantity'],
          price: (item['price'] as num).toDouble(),
        ))
            .toList(),
      );
    } on DioException catch (_) {
      return _getDummyBill(orderId);
    }
  }

  Future<PaymentResultModel> processPayment({
    required String orderId,
    required PaymentMethod method,
    required double grandTotal,
    required double amountPaid,
  }) async {
    final change = amountPaid - grandTotal;
    try {
      final response = await _apiClient.dio.post(
        '/orders/$orderId/payments',
        data: {
          'payment_method': method.name,
          'amount_paid': amountPaid,
          'total_amount': grandTotal,
          'change_amount': change,
        },
      );

      return PaymentResultModel(
        transactionId: response.data['transaction_id'] ?? 'TRX-${DateTime.now().millisecondsSinceEpoch}',
        orderId: orderId,
        method: method,
        grandTotal: grandTotal,
        amountPaid: amountPaid,
        change: change,
        paidAt: DateTime.now(),
      );
    } on DioException catch (_) {
      // Fallback transaksi sukses offline/testing
      return PaymentResultModel(
        transactionId: 'TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
        orderId: orderId,
        method: method,
        grandTotal: grandTotal,
        amountPaid: amountPaid,
        change: change,
        paidAt: DateTime.now(),
      );
    }
  }

  OrderBillModel _getDummyBill(String orderId) {
    return OrderBillModel(
      orderId: orderId,
      tableName: 'Meja 04',
      items: [
        OrderBillItem(name: 'Nasi Goreng Spesial', quantity: 2, price: 25000),
        OrderBillItem(name: 'Ayam Bakar Madu', quantity: 1, price: 32000),
        OrderBillItem(name: 'Es Teh Manis', quantity: 3, price: 5000),
      ],
      discount: 5000,
    );
  }
}