import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';

class BluetoothPrinterService {
  BluetoothConnection? _connection;
  bool _isConnected = false;

  // Singleton pattern
  static final BluetoothPrinterService _instance =
      BluetoothPrinterService._internal();
  factory BluetoothPrinterService() => _instance;
  BluetoothPrinterService._internal();

  // Discover available devices
  Future<List<BluetoothDevice>> getAvailableDevices() async {
    try {
      List<BluetoothDevice> devices = await FlutterBluetoothSerial.instance
          .getBondedDevices();
      return devices
          .where(
            (device) =>
                device.name?.contains('Printer') == true ||
                device.name?.contains('BT') == true ||
                device.name?.contains('POS') == true,
          )
          .toList();
    } catch (e) {
      debugPrint('Error discovering devices: $e');
      return [];
    }
  }

  // Connect to device
  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      _connection = await BluetoothConnection.toAddress(device.address);
      _isConnected = true;
      debugPrint('Connected to ${device.name}');
      return true;
    } catch (e) {
      debugPrint('Failed to connect: $e');
      _isConnected = false;
      return false;
    }
  }

  // Disconnect
  Future<void> disconnect() async {
    await _connection?.close();
    _isConnected = false;
    _connection = null;
    debugPrint('Disconnected from printer');
  }

  // Check connection
  bool get isConnected => _isConnected;

  // Print kitchen receipt
  Future<void> printKitchenReceipt(Order order) async {
    if (!_isConnected || _connection == null) {
      throw Exception('Printer not connected');
    }

    final receipt = _buildKitchenReceipt(order);
    await _printRawText(receipt);
  }

  // Print customer receipt
  Future<void> printCustomerReceipt(Order order, Payment payment) async {
    if (!_isConnected || _connection == null) {
      throw Exception('Printer not connected');
    }

    final receipt = _buildCustomerReceipt(order, payment);
    await _printRawText(receipt);
  }

  // Test print
  Future<void> testPrint() async {
    if (!_isConnected || _connection == null) {
      throw Exception('Printer not connected');
    }

    DateTime now = DateTime.now();
    final testText =
        '''
        [TEST PRINT]
        Ikan Bakar Sederhana
        Jl. Ikan Bakar No. 123
        -------------------
        Tanggal: $now
        -------------------
        Status: OK
        -------------------
        ''';

    await _printRawText(testText);
  }

  // Raw text printing
  Future<void> _printRawText(String text) async {
    try {
      // Convert text to bytes
      Uint8List bytes = Uint8List.fromList(utf8.encode(text));

      // Add print commands (ESC/POS)
      List<int> commands = [];

      // Initialize printer
      commands.addAll([0x1B, 0x40]); // ESC @

      // Set alignment center
      commands.addAll([0x1B, 0x61, 0x01]); // ESC a 1

      // Add text
      commands.addAll(bytes);

      // Line feed and cut
      commands.addAll([0x0A, 0x0A, 0x0A, 0x0A, 0x0A]); // 5x line feed
      commands.addAll([0x1D, 0x56, 0x00]); // Cut paper

      // Send to printer
      _connection!.output.add(Uint8List.fromList(commands));
      await _connection!.output.allSent;

      debugPrint('Print success');
    } catch (e) {
      debugPrint('Print error: $e');
      throw Exception('Print failed: $e');
    }
  }

  // Build kitchen receipt
  String _buildKitchenReceipt(Order order) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('[RUMAH MAKAN IKAN BAKAR]');
    buffer.writeln('=======================');

    // Order info
    buffer.writeln('Order: ${order.orderNumber}');
    buffer.writeln('Jenis: ${order.type.displayName}');
    buffer.writeln('Waktu: ${order.formattedTime}');

    if (order.type == OrderType.dineIn) {
      buffer.writeln('Meja: ${order.tableNumber ?? '-'}');
      buffer.writeln('Tamu: ${order.guestCount} orang');
    }

    buffer.writeln('Nama: ${order.customerName}');
    if (order.phone != null && order.phone!.isNotEmpty) {
      buffer.writeln('Telp: ${order.phone}');
    }

    buffer.writeln('=======================');

    // Items
    for (var item in order.items) {
      // TODO: Get item name from menu ID
      buffer.writeln('${item.quantity}x [ITEM]');
      if (item.notes != null && item.notes!.isNotEmpty) {
        buffer.writeln('   Catatan: ${item.notes}');
      }
    }

    buffer.writeln('=======================');
    buffer.writeln('*BELUM BAYAR*');
    buffer.writeln('');
    buffer.writeln('');
    buffer.writeln(''); // Extra space for tear-off

    return buffer.toString();
  }

  // Build customer receipt
  String _buildCustomerReceipt(Order order, Payment payment) {
    final buffer = StringBuffer();

    // Header with larger text
    buffer.writeln('     RUMAH MAKAN IKAN BAKAR');
    buffer.writeln('      Jl. Ikan Bakar No. 123');
    buffer.writeln('===============================');

    // Order info
    buffer.writeln('Order   : ${order.orderNumber}');
    buffer.writeln('Jenis   : ${order.type.displayName}');

    if (order.type == OrderType.dineIn) {
      buffer.writeln('Meja    : ${order.tableNumber ?? '-'}');
      buffer.writeln('Tamu    : ${order.guestCount} orang');
    }

    buffer.writeln('Nama    : ${order.customerName}');
    buffer.writeln('Waktu   : ${order.formattedTime} ${order.formattedDate}');
    buffer.writeln('===============================');

    // Items (TODO: get actual menu names and prices)
    buffer.writeln('Qty  Item               Price');
    buffer.writeln('---  ----               -----');

    double subtotal = 0;
    for (var item in order.items) {
      // Placeholder - need to fetch actual menu data
      final itemName = '[MENU ${item.menuId}]';
      final itemPrice = 0.0; // TODO: Get from menu
      final total = itemPrice * item.quantity;
      subtotal += total;

      buffer.writeln(
        '${item.quantity.toString().padLeft(2)}   ${itemName.padRight(18)} ${_formatCurrency(total)}',
      );

      if (item.notes != null && item.notes!.isNotEmpty) {
        buffer.writeln('      (${item.notes})');
      }
    }

    buffer.writeln('===============================');

    // Totals
    final serviceCharge = order.type == OrderType.dineIn
        ? (subtotal * 0.1.toDouble())
        : 0.0;
    final total = subtotal + serviceCharge;

    buffer.writeln('Subtotal: ${_formatCurrency(subtotal)}');
    if (serviceCharge > 0) {
      buffer.writeln('Service 10%: ${_formatCurrency(serviceCharge)}');
    }
    buffer.writeln('TOTAL: ${_formatCurrency(total)}');

    buffer.writeln('===============================');

    // Payment info
    buffer.writeln('Metode: ${payment.method}');
    buffer.writeln('Bayar: ${_formatCurrency(payment.amount)}');

    if (payment.method.toLowerCase().contains('cash')) {
      buffer.writeln('Kembali: ${_formatCurrency(payment.changeAmount)}');
    } else {
      buffer.writeln('Ref: ${payment.reference ?? '-'}');
    }

    buffer.writeln('===============================');
    buffer.writeln('Terima kasih atas kunjungannya!');
    buffer.writeln('');
    buffer.writeln('');
    buffer.writeln(''); // Extra space

    return buffer.toString();
  }

  String _formatCurrency(double amount) {
    final formated = amount.toInt().toString();
    return 'Rp ${formated.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
