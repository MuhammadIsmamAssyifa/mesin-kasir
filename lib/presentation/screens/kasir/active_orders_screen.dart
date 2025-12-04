import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/presentation/widgets/common/hamburger_menu.dart';
import 'package:ikan_bakar_pos/presentation/widgets/common/base_scaffold.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/order_detail_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/payment_screen.dart';

class ActiveOrdersScreen extends StatefulWidget {
  const ActiveOrdersScreen({super.key});

  @override
  State<ActiveOrdersScreen> createState() => _ActiveOrdersScreenState();
}

class _ActiveOrdersScreenState extends State<ActiveOrdersScreen> {
  List<Order> _activeOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Gunakan WidgetsBinding untuk delay sampai build selesai
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadActiveOrders();
    });
  }

  Future<void> _loadActiveOrders() async {
    if (!mounted) return; // Pastikan widget masih mounted

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    try {
      final orders = await orderProvider.getActiveOrders();

      if (mounted) {
        setState(() {
          _activeOrders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      // Optional: Show error snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _refreshOrders() {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });
    _loadActiveOrders();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: 'Order Aktif',
      drawer: HamburgerMenu.kasirDrawer(context),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: _refreshOrders,
          tooltip: 'Refresh',
        ),
      ],
      body: FutureBuilder<List<Order>>(
        future: Provider.of<OrderProvider>(context).getActiveOrders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(child: Text('Tidak ada order aktif'));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _buildOrderCard(order);
            },
          );
        },
      ),
      // body: _isLoading
      //     ? const Center(child: CircularProgressIndicator())
      //     : _activeOrders.isEmpty
      //     ? const Center(
      //         child: Column(
      //           mainAxisAlignment: MainAxisAlignment.center,
      //           children: [
      //             Icon(Icons.receipt_long, size: 80, color: Colors.grey),
      //             SizedBox(height: 16),
      //             Text(
      //               'Tidak ada order aktif',
      //               style: TextStyle(fontSize: 18, color: Colors.grey),
      //             ),
      //             SizedBox(height: 8),
      //             Text(
      //               'Semua order sudah selesai',
      //               style: TextStyle(color: Colors.grey),
      //             ),
      //           ],
      //         ),
      //       )
      //     : RefreshIndicator(
      //         onRefresh: () async {
      //           await _loadActiveOrders();
      //         },
      //         child: ListView.builder(
      //           padding: const EdgeInsets.all(16),
      //           itemCount: _activeOrders.length,
      //           itemBuilder: (context, index) {
      //             final order = _activeOrders[index];
      //             return _buildOrderCard(order);
      //           },
      //         ),
      //       ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final duration = DateTime.now().difference(order.createdAt);
    final durationText = duration.inMinutes < 60
        ? '${duration.inMinutes}m'
        : '${duration.inHours}h';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailScreen(order: order),
            ),
          ).then((_) => _refreshOrders());
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.type),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.type.displayName.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      order.customerName,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),

              if (order.type == OrderType.dineIn && order.tableNumber != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.table_restaurant,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Meja ${order.tableNumber} • ${order.guestCount} orang',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.items.length} item',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        order.formattedTime,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rp ${order.total.toInt()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        '$durationText yang lalu',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentScreen(order: order),
                      ),
                    ).then((_) => _refreshOrders());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text(
                    'PROSES PEMBAYARAN',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(OrderType type) {
    switch (type) {
      case OrderType.dineIn:
        return Colors.blue;
      case OrderType.takeaway:
        return Colors.orange;
      case OrderType.delivery:
        return Colors.purple;
    }
  }

  @override
  void dispose() {
    // Cleanup jika perlu
    super.dispose();
  }
}
