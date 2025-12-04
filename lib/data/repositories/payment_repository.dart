import 'package:ikan_bakar_pos/data/database/database_helper.dart';
import 'package:ikan_bakar_pos/data/models/payment_model.dart';
import 'package:uuid/uuid.dart';

class PaymentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Uuid _uuid = Uuid();

  Future<Payment> createPayment({
    required String orderId,
    required String method,
    required double amount,
    double changeAmount = 0,
    String? reference,
  }) async {
    final payment = Payment(
      id: _uuid.v4(),
      orderId: orderId,
      method: method,
      amount: amount,
      changeAmount: changeAmount,
      reference: reference,
      createdAt: DateTime.now(),
    );

    await _dbHelper.insert('payments', payment.toMap());
    return payment;
  }

  Future<List<Payment>> getPaymentsByOrderId(String orderId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'payments',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => Payment.fromMap(map)).toList();
  }

  Future<double> getTotalPaymentByOrderId(String orderId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(amount) as total FROM payments 
      WHERE order_id = ?
    ''',
      [orderId],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }
}
