import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/data/repositories/menu_repository.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';

class OrderItemsStep extends StatefulWidget {
  final Function() onNext;
  final Function() onBack;

  const OrderItemsStep({super.key, required this.onNext, required this.onBack});

  @override
  State<OrderItemsStep> createState() => _OrderItemsStepState();
}

class _OrderItemsStepState extends State<OrderItemsStep> {
  final MenuRepository _menuRepository = MenuRepository();
  List<String> _categories = [];
  Map<String, List<Menu>> _menusByCategory = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  Future<void> _loadMenus() async {
    try {
      final categories = await _menuRepository.getCategories();
      final allMenus = await _menuRepository.getAllMenus();

      final Map<String, List<Menu>> categorized = {};
      for (var category in categories) {
        categorized[category] = allMenus
            .where((menu) => menu.category == category)
            .toList();
      }

      setState(() {
        _categories = categories;
        _menusByCategory = categorized;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey.shade50,
          child: Row(
            children: [
              const Text(
                'Pilih Menu',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (orderProvider.selectedItems.isNotEmpty)
                Chip(
                  label: Text('${orderProvider.selectedItems.length} item'),
                  backgroundColor: Colors.green,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
            ],
          ),
        ),

        // Menu List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _categories.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restaurant_menu, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Tidak ada menu tersedia'),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, catIndex) {
                    final category = _categories[catIndex];
                    final menus = _menusByCategory[category] ?? [];

                    return _buildCategorySection(
                      category,
                      menus,
                      orderProvider,
                    );
                  },
                ),
        ),

        // Bottom Bar
        _buildBottomBar(orderProvider),
      ],
    );
  }

  Widget _buildCategorySection(
    String category,
    List<Menu> menus,
    OrderProvider orderProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            category,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
        ...menus
            .map((menu) => _buildMenuItemCard(menu, orderProvider))
            .toList(),
      ],
    );
  }

  Widget _buildMenuItemCard(Menu menu, OrderProvider orderProvider) {
    final existingItem = orderProvider.selectedItems.firstWhere(
      (item) => item['menuId'] == menu.id,
      orElse: () => {},
    );

    final int currentQty = existingItem.isNotEmpty
        ? existingItem['quantity']
        : 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_getMenuIcon(menu.category), color: Colors.green),
        ),
        title: Text(
          menu.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(menu.formattedPrice),
        trailing: Container(
          decoration: BoxDecoration(
            color: currentQty > 0 ? Colors.green.shade50 : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: currentQty > 0 ? Colors.green : Colors.grey.shade300,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (currentQty > 0)
                IconButton(
                  icon: const Icon(Icons.remove, size: 18),
                  color: Colors.red,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    final index = orderProvider.selectedItems.indexWhere(
                      (item) => item['menuId'] == menu.id,
                    );
                    if (index >= 0) {
                      orderProvider.updateItemQuantity(index, currentQty - 1);
                    }
                  },
                ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  currentQty > 0 ? '$currentQty' : 'Tambah',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: currentQty > 0 ? Colors.green : Colors.grey,
                  ),
                ),
              ),

              IconButton(
                icon: Icon(
                  currentQty > 0 ? Icons.add : Icons.add_circle_outline,
                  size: 18,
                ),
                color: Colors.green,
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(),
                onPressed: () {
                  if (currentQty == 0) {
                    orderProvider.addItem({
                      'menuId': menu.id,
                      'name': menu.name,
                      'price': menu.price,
                      'quantity': 1,
                      'notes': null,
                    });
                  } else {
                    final index = orderProvider.selectedItems.indexWhere(
                      (item) => item['menuId'] == menu.id,
                    );
                    orderProvider.updateItemQuantity(index, currentQty + 1);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(OrderProvider orderProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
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
              const Text('Subtotal:', style: TextStyle(fontSize: 14)),
              Text(
                'Rp ${orderProvider.subtotal.toInt()}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          if (orderProvider.selectedOrderType == OrderType.dineIn) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Service 10%:', style: TextStyle(fontSize: 14)),
                Text(
                  'Rp ${orderProvider.serviceCharge.toInt()}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Rp ${orderProvider.grandTotal.toInt()}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: orderProvider.selectedItems.isNotEmpty
                  ? widget.onNext
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: orderProvider.selectedItems.isNotEmpty
                    ? Colors.green
                    : Colors.grey,
              ),
              child: Text(
                orderProvider.selectedItems.isNotEmpty
                    ? 'LANJUT (${orderProvider.selectedItems.length} item)'
                    : 'PILIH MENU TERLEBIH DAHULU',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMenuIcon(String category) {
    switch (category.toLowerCase()) {
      case 'ikan bakar':
        return Icons.set_meal;
      case 'minuman':
        return Icons.local_drink;
      case 'tambahan':
        return Icons.add_circle;
      default:
        return Icons.restaurant_menu;
    }
  }
}
