import 'package:flutter/foundation.dart';
import '../../features/payments/domain/payment_model.dart';

class WhatsAppService {
  static String generateReceiptWhatsAppMessage({
    required OrderBillModel bill,
    required PaymentResultModel payment,
    required String customerPhoneNumber,
  }) {
    final StringBuffer sb = StringBuffer();
    sb.writeln('*--- STRUK DIGITAL RESTOHUB ---*');
    sb.writeln('No. Trans: ${payment.transactionId}');
    sb.writeln('Meja: ${bill.tableName}');
    sb.writeln('--------------------------------');

    for (var item in bill.items) {
      sb.writeln('${item.name} x${item.quantity} = Rp ${item.totalPrice.toInt()}');
    }

    sb.writeln('--------------------------------');
    sb.writeln('*Total Tagihan:* Rp ${payment.grandTotal.toInt()}');
    sb.writeln('*Metode Bayar:* ${payment.method.name.toUpperCase()}');
    sb.writeln('*Kembali:* Rp ${payment.change.toInt()}');
    sb.writeln('\nTerima kasih telah berkunjung!');

    final encodedMessage = Uri.encodeComponent(sb.toString());
    final cleanPhone = customerPhoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final waUrl = 'https://wa.me/$cleanPhone?text=$encodedMessage';

    debugPrint('WhatsApp Receipt URL: $waUrl');
    return waUrl;
  }
}