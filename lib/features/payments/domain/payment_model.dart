enum PaymentMethod { cash, qris, edc }

class OrderBillItem {
  final String name;
  final int quantity;
  final double price;

  OrderBillItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  double get totalPrice => price * quantity;
}

// Typedef alias agar jika ada berkas yang memanggil BillItemModel tetap berjalan tanpa error
typedef BillItemModel = OrderBillItem;

class OrderBillModel {
  final String orderId;
  final String tableName;
  final List<OrderBillItem> items;
  final double discount;
  final double taxRate; // Default 0.10 (10%)
  final double serviceRate; // Default 0.05 (5%)

  OrderBillModel({
    required this.orderId,
    required this.tableName,
    required this.items,
    this.discount = 0.0,
    this.taxRate = 0.10,
    this.serviceRate = 0.05,
  });

  // Kalkulasi Otomatis
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get taxAmount => (subtotal - discount) * taxRate;
  double get serviceAmount => (subtotal - discount) * serviceRate;
  double get grandTotal => (subtotal - discount) + taxAmount + serviceAmount;

  // Alias getter untuk kompatibilitas tampilan UI (payment_screen.dart)
  double get tax => taxAmount;
  double get serviceFee => serviceAmount;
}

class PaymentResultModel {
  final String transactionId;
  final String orderId;
  final PaymentMethod method;
  final double grandTotal;
  final double amountPaid;
  final double change;
  final DateTime paidAt;

  PaymentResultModel({
    required this.transactionId,
    required this.orderId,
    required this.method,
    required this.grandTotal,
    required this.amountPaid,
    required this.change,
    required this.paidAt,
  });

  // Alias getter untuk kompatibilitas service
  String get paymentId => transactionId;
  DateTime get timestamp => paidAt;
}