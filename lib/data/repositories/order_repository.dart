import 'package:ikan_bakar_pos/data/database/database_helper.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';
import 'package:ikan_bakar_pos/data/repositories/payment_repository.dart';
import 'package:ikan_bakar_pos/data/models/order_item_model.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:sqflite/sqflite.dart';

class OrderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = Uuid();

  Future<String> _generateOrderNumber(OrderType type) async {
    final today = DateFormat('yyMMdd').format(DateTime.now());
    final code = type.code;

    // Hitung order hari ini dengan type yang sama
    final db = await _dbHelper.database;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('''
      SELECT COUNT(*) FROM orders 
      WHERE order_number LIKE '$code%' 
      AND DATE(created_at) = DATE('now')
      '''),
        ) ??
        0;

    final sequential = (count + 1).toString().padLeft(3, '0');
    return '$code$sequential';
  }

  Future<Order> createOrder({
    required OrderType type,
    required String customerName,
    int guestCount = 1,
    String? tableNumber,
    String? phone,
    String? address,
    required List<Map<String, dynamic>> items,
  }) async {
    final orderId = _uuid.v4();
    final orderNumber = await _generateOrderNumber(type);

    // Calculate total
    double total = 0;
    for (var item in items) {
      total += item['price'] * item['quantity'];
    }

    // Add service charge 10% for dine-in
    if (type == OrderType.dineIn) {
      total += total * 0.1;
    }

    final order = Order(
      id: orderId,
      orderNumber: orderNumber,
      type: type,
      customerName: customerName,
      guestCount: guestCount,
      tableNumber: tableNumber,
      phone: phone,
      address: address,
      total: total,
      status: OrderStatus.active,
      createdAt: DateTime.now(),
      items: [],
    );

    // Save order to database
    await _dbHelper.insert('orders', order.toMap());

    // Save order items
    for (var item in items) {
      final orderItem = OrderItem(
        id: _uuid.v4(),
        orderId: orderId,
        menuId: item['menuId'],
        quantity: item['quantity'],
        notes: item['notes'],
      );
      await _dbHelper.insert('order_items', orderItem.toMap());
    }

    return order;
  }

  Future<List<Order>> getActiveOrders() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'orders',
      where: 'status = ?',
      whereArgs: ['active'],
      orderBy: 'created_at DESC',
    );

    final orders = <Order>[];
    for (var map in maps) {
      final order = Order.fromMap(map);

      // Load items
      final itemMaps = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      order.items = itemMaps.map((e) => OrderItem.fromMap(e)).toList();
      orders.add(order);
    }

    return orders;
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _dbHelper.update(
      'orders',
      {'status': status.toString().split('.').last},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<void> completeOrderPayment({
    required String orderId,
    required String paymentMethod,
    required double amountPaid,
    double changeAmount = 0,
    String? reference,
  }) async {
    final db = await _dbHelper.database;

    // Create payment record
    final paymentRepo = PaymentRepository();
    await paymentRepo.createPayment(
      orderId: orderId,
      method: paymentMethod,
      amount: amountPaid,
      changeAmount: changeAmount,
      reference: reference,
    );

    // Update order status to paid
    await db.update(
      'orders',
      {'status': 'paid'},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  Future<bool> isOrderPaid(String orderId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'orders',
      columns: ['status'],
      where: 'id = ?',
      whereArgs: [orderId],
    );

    if (maps.isNotEmpty) {
      return maps.first['status'] == 'paid';
    }
    return false;
  }

  Future<Order?> getOrderById(String orderId) async {
    final db = await _dbHelper.database;
    final orderMaps = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [orderId],
    );

    if (orderMaps.isEmpty) return null;

    final order = Order.fromMap(orderMaps.first);

    // Load items
    final itemMaps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [order.id],
    );

    order.items = itemMaps.map((e) => OrderItem.fromMap(e)).toList();

    // Load menu names for items
    final menuMap = <String, Menu>{};
    for (var item in order.items) {
      final menuMaps = await db.query(
        'menu',
        where: 'id = ?',
        whereArgs: [item.menuId],
      );

      if (menuMaps.isNotEmpty) {
        menuMap[item.menuId] = Menu.fromMap(menuMaps.first);
      }
    }

    return order;
  }

  Future<void> addItemToOrder({
    required String orderId,
    required String menuId,
    required int quantity,
    String? notes,
  }) async {
    final db = await _dbHelper.database;

    // Check if item already exists in order
    final existingItems = await db.query(
      'order_items',
      where: 'order_id = ? AND menu_id = ? AND notes = ?',
      whereArgs: [orderId, menuId, notes ?? ''],
    );

    if (existingItems.isNotEmpty) {
      // Update quantity
      final existing = existingItems.first;
      final newQuantity = (existing['quantity'] as int) + quantity;

      await db.update(
        'order_items',
        {'quantity': newQuantity},
        where: 'id = ?',
        whereArgs: [existing['id']],
      );
    } else {
      // Insert new item
      final item = OrderItem(
        id: _uuid.v4(),
        orderId: orderId,
        menuId: menuId,
        quantity: quantity,
        notes: notes,
      );

      await _dbHelper.insert('order_items', item.toMap());
    }

    // Update order total
    await _updateOrderTotal(orderId);
  }

  Future<void> _updateOrderTotal(String orderId) async {
    final db = await _dbHelper.database;

    // Calculate new total
    final result = await db.rawQuery(
      '''
      SELECT 
        SUM(m.price * oi.quantity) as subtotal,
        o.type
      FROM order_items oi
      JOIN menu m ON oi.menu_id = m.id
      JOIN orders o ON oi.order_id = o.id
      WHERE oi.order_id = ?
      GROUP BY o.type
    ''',
      [orderId],
    );

    if (result.isNotEmpty) {
      double subtotal = (result.first['subtotal'] as num?)?.toDouble() ?? 0;
      final type = result.first['type'] as String;

      // Add service charge for dine-in
      double total = subtotal;
      if (type == 'dineIn') {
        total += subtotal * 0.1;
      }

      await db.update(
        'orders',
        {'total': total},
        where: 'id = ?',
        whereArgs: [orderId],
      );
    }
  }

  Future<void> removeOrderItem(String itemId) async {
    final db = await _dbHelper.database;

    // Get orderId first
    final item = await db.query(
      'order_items',
      where: 'id = ?',
      whereArgs: [itemId],
    );

    if (item.isNotEmpty) {
      final orderId = item.first['order_id'] as String;

      // Delete item
      await _dbHelper.delete(
        'order_items',
        where: 'id = ?',
        whereArgs: [itemId],
      );

      // Update order total
      await _updateOrderTotal(orderId);
    }
  }

  Future<List<Order>> getTodayOrders() async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery('''
      SELECT * FROM orders 
      WHERE DATE(created_at) = DATE('now', 'localtime')
      ORDER BY created_at DESC
    ''');

    final orders = <Order>[];
    for (var map in maps) {
      final order = Order.fromMap(map);

      // Load items
      final itemMaps = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      order.items = itemMaps.map((e) => OrderItem.fromMap(e)).toList();
      orders.add(order);
    }

    return orders;
  }
}
