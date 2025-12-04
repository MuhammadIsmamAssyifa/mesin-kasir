class Payment {
  String id;
  String orderId;
  String method; // cash, dana, bri
  double amount;
  double changeAmount;
  String? reference; // untuk transfer
  DateTime createdAt;

  Payment({
    required this.id,
    required this.orderId,
    required this.method,
    required this.amount,
    this.changeAmount = 0,
    this.reference,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'method': method,
      'amount': amount,
      'change_amount': changeAmount,
      'reference': reference,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      orderId: map['order_id'],
      method: map['method'],
      amount: map['amount'],
      changeAmount: map['change_amount'] ?? 0,
      reference: map['reference'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
