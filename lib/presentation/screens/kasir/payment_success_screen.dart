import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Order order;
  final Payment payment;

  const PaymentSuccessScreen({
    super.key,
    required this.order,
    required this.payment,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),

            const SizedBox(height: 24),

            const Text(
              'PEMBAYARAN BERHASIL',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 32),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoRow('Nomor Order', order.orderNumber),
                    _buildInfoRow('Total', 'Rp ${order.total.toInt()}'),
                    _buildInfoRow('Metode', payment.method),
                    if (payment.changeAmount > 0)
                      _buildInfoRow(
                        'Kembalian',
                        'Rp ${payment.changeAmount.toInt()}',
                      ),
                    if (payment.reference != null &&
                        payment.reference!.isNotEmpty)
                      _buildInfoRow('Referensi', payment.reference!),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Struk telah dicetak',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                ),
                child: const Text(
                  'KEMBALI KE MENU UTAMA',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  // Stay in current context for next order
                  Navigator.pop(context);
                },
                child: const Text('ORDER BARU'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
