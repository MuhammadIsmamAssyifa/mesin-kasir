import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/add_item_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Order _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final updatedOrder = await orderProvider.getOrderById(_order.id);
    if (updatedOrder != null) {
      setState(() {
        _order = updatedOrder;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtotal = _order.type == OrderType.dineIn
        ? _order.total / 1.1
        : _order.total;
    final serviceCharge = _order.type == OrderType.dineIn
        ? _order.total * 0.1
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${_order.orderNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrderDetails,
          ),
        ],
      ),
      body: Column(
        children: [
          // Order Info Header
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _order.customerName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(_order.type.displayName),
                      backgroundColor: _getTypeColor(_order.type),
                    ),
                  ],
                ),

                if (_order.type == OrderType.dineIn) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.table_restaurant, size: 18),
                      const SizedBox(width: 8),
                      Text('Meja: ${_order.tableNumber ?? '-'}'),
                      const SizedBox(width: 16),
                      const Icon(Icons.people, size: 18),
                      const SizedBox(width: 8),
                      Text('${_order.guestCount} orang'),
                    ],
                  ),
                ],

                if (_order.phone != null && _order.phone!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 18),
                      const SizedBox(width: 8),
                      Text(_order.phone!),
                    ],
                  ),
                ],

                if (_order.address != null && _order.address!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_order.address!)),
                    ],
                  ),
                ],

                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 18),
                    const SizedBox(width: 8),
                    Text('${_order.formattedTime} • ${_order.formattedDate}'),
                  ],
                ),
              ],
            ),
          ),

          // Items List
          Expanded(
            child: _order.items.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Belum ada item',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _order.items.length,
                    itemBuilder: (context, index) {
                      final item = _order.items[index];
                      return _buildItemCard(item, index);
                    },
                  ),
          ),

          // Total Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal:'),
                    Text('Rp ${subtotal.toInt()}'),
                  ],
                ),

                if (_order.type == OrderType.dineIn) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Service 10%:'),
                      Text('Rp ${serviceCharge.toInt()}'),
                    ],
                  ),
                ],

                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'Rp ${_order.total.toInt()}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddItemScreen(order: _order),
                            ),
                          ).then((_) => _loadOrderDetails());
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('TAMBAH ITEM'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          // Will be handled by parent
                        },
                        icon: const Icon(Icons.payment),
                        label: const Text('BAYAR'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(OrderItem item, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey.shade100,
          child: Text(
            item.quantity.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text('Menu ID: ${item.menuId}'), // TODO: Get menu name
        subtitle: item.notes != null && item.notes!.isNotEmpty
            ? Text('Catatan: ${item.notes}')
            : null,
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _removeItem(item.id),
        ),
      ),
    );
  }

  Future<void> _removeItem(String itemId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: const Text('Yakin ingin menghapus item ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final orderProvider = Provider.of<OrderProvider>(
          context,
          listen: false,
        );
        await orderProvider.removeOrderItem(itemId);
        await _loadOrderDetails();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _getTypeColor(OrderType type) {
    switch (type) {
      case OrderType.dineIn:
        return Colors.blue.shade100;
      case OrderType.takeaway:
        return Colors.orange.shade100;
      case OrderType.delivery:
        return Colors.purple.shade100;
    }
  }
}
