import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';

class DummyPrinterService {
  bool _isConnected = true;

  bool get isConnected => _isConnected;

  Future<void> printKitchenReceipt(Order order) async {
    print('=== DUMMY KITCHEN RECEIPT ===');
    print('Order: ${order.orderNumber}');
    print('Customer: ${order.customerName}');
    print('Items: ${order.items.length}');
    print('Total: Rp ${order.total.toInt()}');
    print('===========================');
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> printCustomerReceipt(Order order, Payment payment) async {
    print('=== DUMMY CUSTOMER RECEIPT ===');
    print('Order: ${order.orderNumber}');
    print('Total: Rp ${order.total.toInt()}');
    print('Method: ${payment.method}');
    print('Change: Rp ${payment.changeAmount.toInt()}');
    print('============================');
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> testPrint() async {
    print('=== TEST PRINT ===');
    print('Dummy printer working!');
    print('==================');
  }
}
