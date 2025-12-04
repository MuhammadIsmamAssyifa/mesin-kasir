import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/repositories/order_repository.dart';
import 'package:ikan_bakar_pos/data/repositories/menu_repository.dart';

class OrderProvider with ChangeNotifier {
  final OrderRepository _orderRepository = OrderRepository();
  final MenuRepository _menuRepository = MenuRepository();

  // Step 1: Order Type
  OrderType? _selectedOrderType;
  OrderType? get selectedOrderType => _selectedOrderType;

  // Step 2: Selected Items
  final List<Map<String, dynamic>> _selectedItems = [];
  List<Map<String, dynamic>> get selectedItems => _selectedItems;

  // Step 3: Customer Info
  String _customerName = 'Pelanggan';
  int _guestCount = 1;
  String? _tableNumber;
  String? _phone;
  String? _address;

  // Getters
  String get customerName => _customerName;
  int get guestCount => _guestCount;
  String? get tableNumber => _tableNumber;
  String? get phone => _phone;
  String? get address => _address;

  double get subtotal {
    double total = 0;
    for (var item in _selectedItems) {
      total += item['price'] * item['quantity'];
    }
    return total;
  }

  double get serviceCharge {
    if (_selectedOrderType == OrderType.dineIn) {
      return subtotal * 0.1;
    }
    return 0;
  }

  double get grandTotal => subtotal + serviceCharge;

  // Methods
  void setOrderType(OrderType type) {
    _selectedOrderType = type;
    notifyListeners();
  }

  void addItem(Map<String, dynamic> item) {
    final existingIndex = _selectedItems.indexWhere(
      (i) => i['menuId'] == item['menuId'] && i['notes'] == item['notes'],
    );

    if (existingIndex >= 0) {
      _selectedItems[existingIndex]['quantity'] += item['quantity'];
    } else {
      _selectedItems.add(item);
    }

    notifyListeners();
  }

  void updateItemQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _selectedItems.removeAt(index);
    } else {
      _selectedItems[index]['quantity'] = quantity;
    }
    notifyListeners();
  }

  void removeItem(int index) {
    _selectedItems.removeAt(index);
    notifyListeners();
  }

  void updateCustomerInfo({
    String? name,
    int? guestCount,
    String? tableNumber,
    String? phone,
    String? address,
  }) {
    if (name != null) _customerName = name;
    if (guestCount != null) _guestCount = guestCount;
    if (tableNumber != null) _tableNumber = tableNumber;
    if (phone != null) _phone = phone;
    if (address != null) _address = address;
    notifyListeners();
  }

  void resetOrder() {
    _selectedOrderType = null;
    _selectedItems.clear();
    _customerName = 'Pelanggan';
    _guestCount = 1;
    _tableNumber = null;
    _phone = null;
    _address = null;
    notifyListeners();
  }

  Future<Order> createOrder() async {
    if (_selectedOrderType == null || _selectedItems.isEmpty) {
      throw Exception('Order type atau items belum dipilih');
    }

    final order = await _orderRepository.createOrder(
      type: _selectedOrderType!,
      customerName: _customerName,
      guestCount: _guestCount,
      tableNumber: _tableNumber,
      phone: _phone,
      address: _address,
      items: _selectedItems,
    );

    // Reset setelah order dibuat
    resetOrder();

    return order;
  }

  Future<List<Order>> getActiveOrders() async {
    return await _orderRepository.getActiveOrders();
  }

  Future<Order?> getOrderById(String orderId) async {
    return await _orderRepository.getOrderById(orderId);
  }

  Future<void> addItemToOrder({
    required String orderId,
    required String menuId,
    required int quantity,
    String? notes,
  }) async {
    await _orderRepository.addItemToOrder(
      orderId: orderId,
      menuId: menuId,
      quantity: quantity,
      notes: notes,
    );
    notifyListeners();
  }

  Future<void> removeOrderItem(String itemId) async {
    await _orderRepository.removeOrderItem(itemId);
    notifyListeners();
  }

  Future<List<Order>> getTodayOrders() async {
    return await _orderRepository.getTodayOrders();
  }

  Future<void> completeOrderPayment({
    required String orderId,
    required String paymentMethod,
    required double amountPaid,
    double changeAmount = 0,
    String? reference,
  }) async {
    await _orderRepository.completeOrderPayment(
      orderId: orderId,
      paymentMethod: paymentMethod,
      amountPaid: amountPaid,
      changeAmount: changeAmount,
      reference: reference,
    );
    notifyListeners();
  }
}
