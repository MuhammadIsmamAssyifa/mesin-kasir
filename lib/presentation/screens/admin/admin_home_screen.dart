import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/menu_management_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/reports_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/settings_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/kasir_home_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/common/printer_settings_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  DateTime _selectedDate = DateTime.now();
  double _todayRevenue = 0;
  int _todayOrders = 0;
  int _activeOrders = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    // Get today's data
    final todayOrders = await orderProvider.getTodayOrders();
    final paidOrders = todayOrders.where(
      (order) => order.status == OrderStatus.paid,
    );

    // Get active orders
    final activeOrders = await orderProvider.getActiveOrders();

    // Calculate metrics
    final revenue = paidOrders.fold(0.0, (sum, order) => sum + order.total);
    final orderCount = paidOrders.length;

    setState(() {
      _todayRevenue = revenue;
      _todayOrders = orderCount;
      _activeOrders = activeOrders.length;
      _isLoading = false;
    });
  }

  void _refreshDashboard() {
    setState(() {
      _isLoading = true;
    });
    _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, dd MMMM yyyy').format(now);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshDashboard,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              // Switch to kasir mode
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const KasirHomeScreen(),
                ),
              );
            },
            tooltip: 'Switch to Kasir',
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Card
                    Card(
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Admin Dashboard',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _buildStatChip(
                                  icon: Icons.today,
                                  label: 'Hari Ini',
                                  onTap: () {
                                    setState(() {
                                      _selectedDate = DateTime.now();
                                    });
                                    _loadDashboardData();
                                  },
                                  isSelected: _isToday(_selectedDate),
                                ),
                                const SizedBox(width: 8),
                                _buildStatChip(
                                  icon: Icons.calendar_month,
                                  label: 'Pilih Tanggal',
                                  onTap: _selectDate,
                                  isSelected: !_isToday(_selectedDate),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Statistics Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1,
                      children: [
                        _buildStatCard(
                          icon: Icons.attach_money,
                          title: 'Pendapatan',
                          value: 'Rp ${_todayRevenue.toInt()}',
                          color: Colors.green,
                          subtitle: 'Hari ini',
                        ),

                        _buildStatCard(
                          icon: Icons.receipt,
                          title: 'Transaksi',
                          value: '$_todayOrders',
                          color: Colors.blue,
                          subtitle: 'Order berhasil',
                        ),

                        _buildStatCard(
                          icon: Icons.pending_actions,
                          title: 'Order Aktif',
                          value: '$_activeOrders',
                          color: Colors.orange,
                          subtitle: 'Belum bayar',
                          onTap: () {
                            // Navigate to active orders
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const KasirHomeScreen(),
                              ),
                            );
                          },
                        ),

                        _buildStatCard(
                          icon: Icons.people,
                          title: 'Rata-rata',
                          value: _todayOrders > 0
                              ? 'Rp ${(_todayRevenue / _todayOrders).toInt()}'
                              : 'Rp 0',
                          color: Colors.purple,
                          subtitle: 'Per transaksi',
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Quick Actions
                    const Text(
                      'Manajemen',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.3,
                      children: [
                        _buildActionCard(
                          icon: Icons.restaurant_menu,
                          title: 'Menu',
                          subtitle: 'Kelola menu makanan',
                          color: Colors.blue,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MenuManagementScreen(),
                              ),
                            );
                          },
                        ),

                        _buildActionCard(
                          icon: Icons.bar_chart,
                          title: 'Laporan',
                          subtitle: 'Analisis penjualan',
                          color: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ReportsScreen(),
                              ),
                            );
                          },
                        ),

                        _buildActionCard(
                          icon: Icons.settings,
                          title: 'Pengaturan',
                          subtitle: 'PIN, printer, dll',
                          color: Colors.orange,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),

                        _buildActionCard(
                          icon: Icons.backup,
                          title: 'Backup',
                          subtitle: 'Ekspor data',
                          color: Colors.purple,
                          onTap: () {
                            _showBackupDialog();
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Recent Transactions
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Transaksi Terbaru',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const ReportsScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text('Lihat Semua'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildRecentTransactions(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.admin_panel_settings,
                    size: 40,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Admin Mode',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Full Access',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: const Text('Kelola Menu'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MenuManagementScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Laporan'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReportsScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Transaksi'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const KasirHomeScreen(),
                ),
              );
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Pengaturan'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.print),
            title: const Text('Printer'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrinterSettingsScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Backup Data'),
            onTap: _showBackupDialog,
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Switch ke Kasir'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const KasirHomeScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        avatar: Icon(icon, size: 16),
        label: Text(label),
        backgroundColor: isSelected
            ? Theme.of(context).primaryColor.withOpacity(0.1)
            : Colors.grey.shade200,
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Colors.transparent,
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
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
                  if (onTap != null)
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: Colors.grey,
                    ),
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
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTransactions() {
    return FutureBuilder<List<Order>>(
      future: Provider.of<OrderProvider>(
        context,
        listen: false,
      ).getTodayOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada transaksi hari ini'),
          );
        }

        final recentOrders = snapshot.data!
            .where((order) => order.status == OrderStatus.paid)
            .take(5)
            .toList();

        if (recentOrders.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada transaksi yang selesai'),
          );
        }

        return Column(
          children: recentOrders.map((order) {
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
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      // TODO: Load data for selected date
    }
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup Data'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Fitur backup data akan segera tersedia.'),
            SizedBox(height: 16),
            Text('Data tersimpan secara lokal di device.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('TUTUP'),
          ),
        ],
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

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
