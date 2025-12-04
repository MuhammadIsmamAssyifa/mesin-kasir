import 'package:intl/intl.dart';

enum OrderType { dineIn, takeaway, delivery }

enum OrderStatus { active, paid, cancelled }

extension OrderTypeExtension on OrderType {
  String get displayName {
    switch (this) {
      case OrderType.dineIn:
        return 'Dine-in';
      case OrderType.takeaway:
        return 'Takeaway';
      case OrderType.delivery:
        return 'Delivery';
    }
  }

  String get code {
    switch (this) {
      case OrderType.dineIn:
        return 'A';
      case OrderType.takeaway:
        return 'TA';
      case OrderType.delivery:
        return 'DL';
    }
  }
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.active:
        return 'Aktif';
      case OrderStatus.paid:
        return 'Lunas';
      case OrderStatus.cancelled:
        return 'Batal';
    }
  }
}

class Order {
  String id;
  String orderNumber;
  OrderType type;
  String customerName;
  int guestCount;
  String? tableNumber;
  String? phone;
  String? address;
  double total;
  OrderStatus status;
  DateTime createdAt;
  List<OrderItem> items;

  Order({
    required this.id,
    required this.orderNumber,
    required this.type,
    this.customerName = 'Pelanggan',
    this.guestCount = 1,
    this.tableNumber,
    this.phone,
    this.address,
    this.total = 0,
    this.status = OrderStatus.active,
    required this.createdAt,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_number': orderNumber,
      'type': type.toString().split('.').last,
      'customer_name': customerName,
      'guest_count': guestCount,
      'table_number': tableNumber,
      'phone': phone,
      'address': address,
      'total': total,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'],
      orderNumber: map['order_number'],
      type: OrderType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
      ),
      customerName: map['customer_name'] ?? 'Pelanggan',
      guestCount: map['guest_count'] ?? 1,
      tableNumber: map['table_number'],
      phone: map['phone'],
      address: map['address'],
      total: map['total'] ?? 0,
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
      ),
      createdAt: DateTime.parse(map['created_at']),
      items: [], // Items akan di-load terpisah
    );
  }

  String get formattedTime {
    return DateFormat('HH:mm').format(createdAt);
  }

  String get formattedDate {
    return DateFormat('dd/MM/yyyy').format(createdAt);
  }
}

class OrderItem {
  String id;
  String orderId;
  String menuId;
  int quantity;
  String? notes;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.menuId,
    required this.quantity,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'menu_id': menuId,
      'quantity': quantity,
      'notes': notes,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'],
      orderId: map['order_id'],
      menuId: map['menu_id'],
      quantity: map['quantity'],
      notes: map['notes'],
    );
  }
}
