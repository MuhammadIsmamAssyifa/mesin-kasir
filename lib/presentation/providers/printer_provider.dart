import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/core/utils/printers/dummy_printer_service.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';

class PrinterProvider with ChangeNotifier {
  final DummyPrinterService _printerService = DummyPrinterService();
  bool _isConnected = true;
  String _connectionStatus = 'Connected (Dummy)';

  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;

  Future<void> printKitchenReceipt(Order order) async {
    await _printerService.printKitchenReceipt(order);
  }

  Future<void> printCustomerReceipt(Order order, Payment payment) async {
    await _printerService.printCustomerReceipt(order, payment);
  }

  Future<void> testPrint() async {
    await _printerService.testPrint();
  }

  // Dummy methods untuk compatibility
  Future<List<dynamic>> discoverDevices() async {
    return [];
  }

  Future<void> connectToDevice(dynamic device) async {
    // Do nothing for dummy
  }

  Future<void> disconnect() async {
    // Do nothing for dummy
  }
}
