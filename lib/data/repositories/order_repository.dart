import 'package:ikan_bakar_pos/data/database/database_helper.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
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
}
