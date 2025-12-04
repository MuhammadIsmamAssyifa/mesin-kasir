import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/printer_provider.dart';

class PaymentScreen extends StatefulWidget {
  final Order order;

  const PaymentScreen({super.key, required this.order});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // Payment methods
  final List<String> _paymentMethods = ['Cash', 'DANA', 'BRI Transfer'];

  // Selected values
  String _selectedMethod = 'Cash';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  // State
  double _changeAmount = 0;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Auto-fill amount with order total
    _amountController.text = widget.order.total.toInt().toString();
    _calculateChange();
  }

  void _calculateChange() {
    if (_selectedMethod == 'Cash') {
      final amount = double.tryParse(_amountController.text) ?? 0;
      final total = widget.order.total;
      setState(() {
        _changeAmount = amount > total ? amount - total : 0;
      });
    } else {
      setState(() {
        _changeAmount = 0;
      });
    }
  }

  Future<void> _processPayment() async {
    if (_isProcessing) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nominal yang valid'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedMethod == 'Cash' && amount < widget.order.total) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nominal kurang dari total: Rp ${widget.order.total.toInt()}',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final printerProvider = Provider.of<PrinterProvider>(
        context,
        listen: false,
      );

      // Complete payment
      await orderProvider.completeOrderPayment(
        orderId: widget.order.id,
        paymentMethod: _selectedMethod,
        amountPaid: amount,
        changeAmount: _changeAmount,
        reference: _referenceController.text.isNotEmpty
            ? _referenceController.text
            : null,
      );

      // Get updated order
      final updatedOrder = await orderProvider.getOrderById(widget.order.id);

      if (updatedOrder != null) {
        // Create payment object for receipt
        final payment = Payment(
          id: '',
          orderId: updatedOrder.id,
          method: _selectedMethod,
          amount: amount,
          changeAmount: _changeAmount,
          reference: _referenceController.text.isNotEmpty
              ? _referenceController.text
              : null,
          createdAt: DateTime.now(),
        );

        // Print customer receipt
        try {
          if (printerProvider.isConnected) {
            await printerProvider.printCustomerReceipt(updatedOrder, payment);
          }
        } catch (printError) {
          debugPrint('Print error: $printError');
          // Continue even if print fails
        }

        // Show success dialog
        _showSuccessDialog(updatedOrder, payment);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showSuccessDialog(Order order, Payment payment) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Pembayaran Berhasil'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order: ${order.orderNumber}'),
            Text('Total: Rp ${order.total.toInt()}'),
            Text('Metode: ${payment.method}'),
            if (payment.changeAmount > 0)
              Text('Kembalian: Rp ${payment.changeAmount.toInt()}'),
            const SizedBox(height: 16),
            const Text(
              'Struk telah dicetak. Terima kasih!',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Go back to orders list
            },
            child: const Text('SELESAI'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.order.total;

    return Scaffold(
      appBar: AppBar(title: Text('Pembayaran - ${widget.order.orderNumber}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'RINGKASAN ORDER',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Nama Pelanggan:'),
                        Text(widget.order.customerName),
                      ],
                    ),

                    if (widget.order.type == OrderType.dineIn)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Meja:'),
                            Text(widget.order.tableNumber ?? '-'),
                          ],
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Jumlah Item:'),
                          Text('${widget.order.items.length} item'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal:'),
                        Text('Rp ${_getSubtotal().toInt()}'),
                      ],
                    ),

                    if (widget.order.type == OrderType.dineIn)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Service 10%:'),
                            Text('Rp ${(total * 0.1).toInt()}'),
                          ],
                        ),
                      ),

                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOTAL',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'Rp ${total.toInt()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Payment Method Selection
            const Text(
              'METODE PEMBAYARAN',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _paymentMethods.map((method) {
                return ChoiceChip(
                  label: Text(method),
                  selected: _selectedMethod == method,
                  onSelected: (selected) {
                    setState(() {
                      _selectedMethod = method;
                      _calculateChange();
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Amount Input
            TextField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Nominal Pembayaran',
                hintText: 'Masukkan nominal',
                prefixText: 'Rp ',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calculate),
                  onPressed: () {
                    _amountController.text = total.toInt().toString();
                    _calculateChange();
                  },
                ),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => _calculateChange(),
            ),

            const SizedBox(height: 16),

            // Reference Number (for non-cash)
            if (_selectedMethod != 'Cash')
              TextField(
                controller: _referenceController,
                decoration: InputDecoration(
                  labelText: _selectedMethod == 'DANA'
                      ? 'No. Referensi DANA'
                      : 'No. Referensi BRI',
                  hintText: 'Masukkan nomor referensi',
                  border: const OutlineInputBorder(),
                ),
              ),

            // Change Amount Display (for cash)
            if (_selectedMethod == 'Cash')
              Card(
                color: _changeAmount >= 0
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _changeAmount > 0 ? 'KEMBALIAN' : 'KURANG',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _changeAmount > 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      Text(
                        'Rp ${_changeAmount.abs().toInt()}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: _changeAmount > 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 32),

            // Process Payment Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                ),
                child: _isProcessing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('MEMPROSES...'),
                        ],
                      )
                    : const Text(
                        'PROSES PEMBAYARAN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isProcessing ? null : () => Navigator.pop(context),
                child: const Text('BATAL'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _getSubtotal() {
    return widget.order.type == OrderType.dineIn
        ? widget.order.total / 1.1
        : widget.order.total;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }
}
