import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/presentation/widgets/common/base_scaffold.dart';
import 'package:ikan_bakar_pos/presentation/widgets/common/hamburger_menu.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/printer_provider.dart';
import 'order_create/order_type_step.dart';
import 'order_create/order_items_step.dart';
import 'order_create/customer_info_step.dart';

class OrderCreateScreen extends StatefulWidget {
  const OrderCreateScreen({super.key});

  @override
  State<OrderCreateScreen> createState() => _OrderCreateScreenState();
}

class _OrderCreateScreenState extends State<OrderCreateScreen> {
  int _currentStep = 0;

  final List<Widget> _steps = [];

  @override
  void initState() {
    super.initState();
    _initializeSteps();
  }

  void _initializeSteps() {
    _steps.addAll([
      OrderTypeStep(
        onNext: () {
          setState(() => _currentStep = 1);
        },
      ),

      OrderItemsStep(
        onNext: () {
          setState(() => _currentStep = 2);
        },
        onBack: () {
          setState(() => _currentStep = 0);
        },
      ),

      CustomerInfoStep(
        onCreateOrder: () async {
          await _createOrder();
        },
        onBack: () {
          setState(() => _currentStep = 1);
        },
      ),
    ]);
  }

  Future<void> _createOrder() async {
    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final printerProvider = Provider.of<PrinterProvider>(
        context,
        listen: false,
      );

      final order = await orderProvider.createOrder();

      // Print kitchen receipt
      try {
        await printerProvider.printKitchenReceipt(order);
      } catch (printError) {
        debugPrint('Print error: $printError');
        // Continue even if print fails
      }

      // Show success dialog
      _showSuccessDialog(order);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessDialog(Order order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order Berhasil!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nomor Order: ${order.orderNumber}'),
            Text('Total: Rp ${order.total.toInt()}'),
            const SizedBox(height: 16),
            const Text('Receipt telah dikirim ke printer dapur.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('TUTUP'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<OrderProvider>(context, listen: false).resetOrder();
              setState(() => _currentStep = 0);
            },
            child: const Text('ORDER BARU'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = ['Jenis Order', 'Pilih Menu', 'Data Pelanggan'];

    return BaseScaffold(
      title: stepTitles[_currentStep],
      showBackButton: _currentStep > 0,
      onBackPressed: _currentStep > 0
          ? () {
              setState(() {
                _currentStep--;
              });
            }
          : null,
      drawer: HamburgerMenu.kasirDrawer(context),
      scrollable:
          false,
      body: _steps[_currentStep],
    );
  }
}
