import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/payments/domain/payment_model.dart';

final printerServiceProvider = Provider<PrinterService>((ref) {
  return PrinterService();
});

class PrinterService {
  bool _isConnected = false;
  String? _connectedDeviceName;

  bool get isConnected => _isConnected;
  String? get connectedDeviceName => _connectedDeviceName;

  Future<bool> connectToPrinter(String deviceAddress, String deviceName) async {
    // Simulasi koneksi Bluetooth printer
    await Future.delayed(const Duration(seconds: 1));
    _isConnected = true;
    _connectedDeviceName = deviceName;
    debugPrint('Terhubung ke printer thermal: $deviceName ($deviceAddress)');
    return true;
  }

  Future<bool> printReceipt({
    required OrderBillModel bill,
    required PaymentResultModel payment,
  }) async {
    if (!_isConnected) {
      debugPrint('Printer belum terhubung, mencetak struk secara virtual...');
    }

    // Mengurutkan & memformat teks struk thermal 58mm (32 Karakter per baris)
    final StringBuffer receipt = StringBuffer();
    receipt.writeln('================================');
    receipt.writeln('          RESTOHUB CAFE         ');
    receipt.writeln('   Jl. Melati No. 12, Jakarta   ');
    receipt.writeln('================================');
    receipt.writeln('No. Trans: ${payment.transactionId}');
    receipt.writeln('Meja     : ${bill.tableName}');
    receipt.writeln('Waktu    : ${_formatTime(payment.paidAt)}');
    receipt.writeln('--------------------------------');

    for (var item in bill.items) {
      final itemLine = '${item.name} x${item.quantity}';
      final priceLine = 'Rp ${item.totalPrice.toInt()}';
      receipt.writeln(_padRightLeft(itemLine, priceLine, 32));
    }

    receipt.writeln('--------------------------------');
    receipt.writeln(_padRightLeft('Subtotal', 'Rp ${bill.subtotal.toInt()}', 32));
    if (bill.discount > 0) {
      receipt.writeln(_padRightLeft('Diskon', '-Rp ${bill.discount.toInt()}', 32));
    }
    receipt.writeln(_padRightLeft('Pajak (10%)', 'Rp ${bill.taxAmount.toInt()}', 32));
    receipt.writeln(_padRightLeft('Service (5%)', 'Rp ${bill.serviceAmount.toInt()}', 32));
    receipt.writeln('================================');
    receipt.writeln(_padRightLeft('TOTAL', 'Rp ${payment.grandTotal.toInt()}', 32));
    receipt.writeln(_padRightLeft('Bayar (${payment.method.name.toUpperCase()})', 'Rp ${payment.amountPaid.toInt()}', 32));
    receipt.writeln(_padRightLeft('Kembali', 'Rp ${payment.change.toInt()}', 32));
    receipt.writeln('================================');
    receipt.writeln('    Terima Kasih Atas Kunjungan ');
    receipt.writeln('              Anda!             ');
    receipt.writeln('\n\n');

    debugPrint(receipt.toString());
    return true;
  }

  String _padRightLeft(String left, String right, int width) {
    final spaceCount = width - left.length - right.length;
    if (spaceCount <= 0) return '$left $right';
    return left + (' ' * spaceCount) + right;
  }

  String _formatTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}