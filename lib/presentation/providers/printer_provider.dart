import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:ikan_bakar_pos/core/utils/printers/bluetooth_printer_service.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';

class PrinterProvider with ChangeNotifier {
  final BluetoothPrinterService _printerService = BluetoothPrinterService();
  BluetoothDevice? _connectedDevice;
  bool _isConnecting = false;
  String _connectionStatus = 'Not Connected';

  // Getters
  BluetoothDevice? get connectedDevice => _connectedDevice;
  bool get isConnecting => _isConnecting;
  String get connectionStatus => _connectionStatus;
  bool get isConnected => _printerService.isConnected;

  // Discover devices
  Future<List<BluetoothDevice>> discoverDevices() async {
    return await _printerService.getAvailableDevices();
  }

  // Connect to device
  Future<void> connectToDevice(BluetoothDevice device) async {
    _isConnecting = true;
    _connectionStatus = 'Connecting...';
    notifyListeners();

    try {
      final success = await _printerService.connectToDevice(device);

      if (success) {
        _connectedDevice = device;
        _connectionStatus = 'Connected to ${device.name}';
      } else {
        _connectionStatus = 'Connection failed';
      }
    } catch (e) {
      _connectionStatus = 'Error: $e';
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  // Disconnect
  Future<void> disconnect() async {
    await _printerService.disconnect();
    _connectedDevice = null;
    _connectionStatus = 'Not Connected';
    notifyListeners();
  }

  // Test print
  Future<void> testPrint() async {
    if (!isConnected) {
      throw Exception('Printer not connected');
    }

    await _printerService.testPrint();
  }

  // Print kitchen receipt
  Future<void> printKitchenReceipt(Order order) async {
    if (!isConnected) {
      throw Exception('Printer not connected');
    }

    await _printerService.printKitchenReceipt(order);
  }

  // Print customer receipt
  Future<void> printCustomerReceipt(Order order, Payment payment) async {
    if (!isConnected) {
      throw Exception('Printer not connected');
    }

    await _printerService.printCustomerReceipt(order, payment);
  }
}
