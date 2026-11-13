import 'package:flutter/material.dart';

class VoidOrderDialog extends StatefulWidget {
  final String orderId;
  final String tableName;

  const VoidOrderDialog({
    super.key,
    required this.orderId,
    required this.tableName,
  });

  @override
  State<VoidOrderDialog> createState() => _VoidOrderDialogState();
}

class _VoidOrderDialogState extends State<VoidOrderDialog> {
  final _reasonController = TextEditingController();
  final _pinController = TextEditingController();
  String? _errorText;
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _processVoid() async {
    final reason = _reasonController.text.trim();
    final pin = _pinController.text.trim();

    if (reason.isEmpty) {
      setState(() => _errorText = 'Alasan pembatalan wajib diisi');
      return;
    }
    if (pin.length < 4) {
      setState(() => _errorText = 'PIN Manager harus 4 digit');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    // Simulasi verifikasi PIN Manager (Default PIN: 1234 atau 9999)
    await Future.delayed(const Duration(milliseconds: 800));

    if (pin == '1234' || pin == '9999') {
      if (mounted) {
        Navigator.pop(context, true); // Void disetujui
      }
    } else {
      setState(() {
        _isLoading = false;
        _errorText = 'PIN Manager salah! Akses ditolak.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red),
          const SizedBox(width: 8),
          Text('Void Order ${widget.orderId}'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Meja: ${widget.tableName}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Alasan Pembatalan (Void)',
                hintText: 'Misal: Pelanggan salah pesan / Batal',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: 'PIN Manager (4 Digit)',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _processVoid,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2),
          )
              : const Text('OTORISASI VOID'),
        ),
      ],
    );
  }
}