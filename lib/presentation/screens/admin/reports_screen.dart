import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _endDate = DateTime.now();
  List<Order> _filteredOrders = [];
  bool _isLoading = true;

  double _totalRevenue = 0;
  int _totalTransactions = 0;
  Map<String, int> _orderTypeCount = {};
  Map<String, double> _paymentMethodRevenue = {};

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final allOrders = await orderProvider
        .getTodayOrders(); // TODO: Get by date range

    // Filter paid orders only
    final paidOrders = allOrders
        .where((order) => order.status == OrderStatus.paid)
        .toList();

    // Calculate statistics
    double revenue = 0;
    Map<String, int> typeCount = {};
    Map<String, double> methodRevenue = {};

    for (var order in paidOrders) {
      revenue += order.total;

      // Count by order type
      final typeKey = order.type.displayName;
      typeCount[typeKey] = (typeCount[typeKey] ?? 0) + 1;

      // TODO: Add payment method revenue when payment data is available
    }

    setState(() {
      _filteredOrders = paidOrders;
      _totalRevenue = revenue;
      _totalTransactions = paidOrders.length;
      _orderTypeCount = typeCount;
      _paymentMethodRevenue = methodRevenue;
      _isLoading = false;
    });
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
        _isLoading = true;
      });
      _loadReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Range Selector
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            'Periode Laporan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(DateFormat('dd/MM/yyyy').format(_startDate)),
                              const Text('s/d'),
                              Text(DateFormat('dd/MM/yyyy').format(_endDate)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _selectDateRange,
                              icon: const Icon(Icons.calendar_month),
                              label: const Text('PILIH PERIODE'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Summary Cards
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      _buildSummaryCard(
                        title: 'Total Pendapatan',
                        value: 'Rp ${_totalRevenue.toInt()}',
                        icon: Icons.attach_money,
                        color: Colors.green,
                      ),

                      _buildSummaryCard(
                        title: 'Total Transaksi',
                        value: '$_totalTransactions',
                        icon: Icons.receipt,
                        color: Colors.blue,
                      ),

                      _buildSummaryCard(
                        title: 'Rata-rata',
                        value: _totalTransactions > 0
                            ? 'Rp ${(_totalRevenue / _totalTransactions).toInt()}'
                            : 'Rp 0',
                        icon: Icons.trending_up,
                        color: Colors.orange,
                      ),

                      _buildSummaryCard(
                        title: 'Order Aktif',
                        value:
                            '${_filteredOrders.where((o) => o.status == OrderStatus.active).length}',
                        icon: Icons.pending_actions,
                        color: Colors.purple,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Order Type Distribution
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Distribusi Jenis Order',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._orderTypeCount.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(child: Text(entry.key)),
                                  Text('${entry.value} order'),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Recent Transactions
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Transaksi Terbaru',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._filteredOrders.take(10).map((order) {
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: _getOrderTypeColor(order.type),
                                child: Text(
                                  order.orderNumber.substring(0, 2),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              title: Text(order.customerName),
                              subtitle: Text(
                                '${order.formattedTime} • ${order.items.length} item',
                              ),
                              trailing: Text(
                                'Rp ${order.total.toInt()}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Export Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _exportToExcel();
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('EKSPOR KE EXCEL'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exportToExcel() {
    // TODO: Implement export to Excel
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur ekspor akan segera tersedia'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Color _getOrderTypeColor(OrderType type) {
    switch (type) {
      case OrderType.dineIn:
        return Colors.blue;
      case OrderType.takeaway:
        return Colors.orange;
      case OrderType.delivery:
        return Colors.purple;
    }
  }
}
