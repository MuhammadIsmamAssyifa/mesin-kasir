import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/kasir_home_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/admin_home_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/menu_management_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/reports_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/admin/settings_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/active_orders_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/kasir/order_create_screen.dart';
import 'package:ikan_bakar_pos/presentation/screens/common/printer_settings_screen.dart';

class HamburgerMenu {
  static Drawer kasirDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(
            context,
            title: 'Kasir Mode',
            subtitle: 'Rumah Makan Ikan Bakar',
            icon: Icons.person,
            iconColor: Colors.blue,
          ),

          _buildMenuSectionTitle('Operasional'),

          _buildMenuItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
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

          _buildMenuItem(
            context,
            icon: Icons.add_shopping_cart,
            title: 'Order Baru',
            badgeCount: 0,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrderCreateScreen(),
                ),
              );
            },
          ),

          _buildMenuItem(
            context,
            icon: Icons.list_alt,
            title: 'Order Aktif',
            badgeCount: 0, // TODO: Get actual count
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ActiveOrdersScreen(),
                ),
              );
            },
          ),

          _buildMenuItem(
            context,
            icon: Icons.payment,
            title: 'Pembayaran',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ActiveOrdersScreen(),
                ),
              );
            },
          ),

          _buildDivider(),

          _buildMenuSectionTitle('Tools'),

          _buildMenuItem(
            context,
            icon: Icons.print,
            title: 'Printer Settings',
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

          _buildMenuItem(
            context,
            icon: Icons.bar_chart,
            title: 'Laporan',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReportsScreen()),
              );
            },
          ),

          _buildDivider(),

          _buildMenuSectionTitle('System'),

          _buildMenuItem(
            context,
            icon: Icons.person,
            title: 'Switch to Admin',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminHomeScreen(),
                ),
              );
            },
          ),

          _buildMenuItem(
            context,
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  static Drawer adminDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(
            context,
            title: 'Admin Mode',
            subtitle: 'Full Access',
            icon: Icons.admin_panel_settings,
            iconColor: Colors.green,
          ),

          _buildMenuSectionTitle('Dashboard'),

          _buildMenuItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminHomeScreen(),
                ),
              );
            },
          ),

          _buildDivider(),

          _buildMenuSectionTitle('Management'),

          _buildMenuItem(
            context,
            icon: Icons.restaurant_menu,
            title: 'Kelola Menu',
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

          _buildMenuItem(
            context,
            icon: Icons.bar_chart,
            title: 'Laporan',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReportsScreen()),
              );
            },
          ),

          _buildMenuItem(
            context,
            icon: Icons.payment,
            title: 'Transaksi',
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

          _buildDivider(),

          _buildMenuSectionTitle('System'),

          _buildMenuItem(
            context,
            icon: Icons.settings,
            title: 'Pengaturan',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),

          _buildMenuItem(
            context,
            icon: Icons.print,
            title: 'Printer',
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

          _buildMenuItem(
            context,
            icon: Icons.backup,
            title: 'Backup Data',
            onTap: () {
              Navigator.pop(context);
              // TODO: Show backup dialog
            },
          ),

          _buildDivider(),

          _buildMenuItem(
            context,
            icon: Icons.person,
            title: 'Switch to Kasir',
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

          _buildMenuItem(
            context,
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  static Widget _buildDrawerHeader(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return DrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.9),
            Theme.of(context).primaryColor,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(icon, size: 40, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  static Widget _buildMenuSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  static Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      trailing: badgeCount > 0
          ? CircleAvatar(
              radius: 12,
              backgroundColor: Colors.red,
              child: Text(
                badgeCount.toString(),
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
            )
          : null,
      onTap: onTap,
    );
  }

  static Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1);
  }
}
