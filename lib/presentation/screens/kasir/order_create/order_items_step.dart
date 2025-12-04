import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/repositories/menu_repository.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';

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
  List<Menu> _allMenus = [];
  Map<String, List<Menu>> _menusByCategory = {};

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  Future<void> _loadMenus() async {
    _categories = await _menuRepository.getCategories();
    _allMenus = await _menuRepository.getAllMenus();

    final Map<String, List<Menu>> categorized = {};
    for (var category in _categories) {
      categorized[category] = _allMenus
          .where((menu) => menu.category == category)
          .toList();
    }

    setState(() {
      _menusByCategory = categorized;
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Menu'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
      ),
      body: Column(
        children: [
          // Selected Items Summary
          if (orderProvider.selectedItems.isNotEmpty)
            _buildSelectedItemsSummary(orderProvider),

          // Menu List
          Expanded(
            child: _categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _categories.length,
                    itemBuilder: (context, catIndex) {
                      final category = _categories[catIndex];
                      final menus = _menusByCategory[category] ?? [];

                      return ExpansionTile(
                        title: Text(
                          category,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        children: menus.map((menu) {
                          return _buildMenuItemCard(menu, orderProvider);
                        }).toList(),
                      );
                    },
                  ),
          ),

          // Bottom Bar
          _buildBottomBar(orderProvider),
        ],
      ),
    );
  }

  Widget _buildSelectedItemsSummary(OrderProvider orderProvider) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade100,
      child: Row(
        children: [
          const Icon(Icons.shopping_cart, size: 24),
          const SizedBox(width: 8),
          Text(
            '${orderProvider.selectedItems.length} item',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Text(
            'Total: Rp ${orderProvider.subtotal.toInt()}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.green,
            ),
          ),
        ],
      ),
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
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text(menu.name),
        subtitle: Text(menu.formattedPrice),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (currentQty > 0) ...[
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  final index = orderProvider.selectedItems.indexWhere(
                    (item) => item['menuId'] == menu.id,
                  );
                  if (index >= 0) {
                    orderProvider.updateItemQuantity(index, currentQty - 1);
                  }
                },
              ),
              Text('$currentQty'),
            ],
            IconButton(
              icon: const Icon(Icons.add),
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
    );
  }

  Widget _buildBottomBar(OrderProvider orderProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subtotal: Rp ${orderProvider.subtotal.toInt()}',
                  style: const TextStyle(fontSize: 14),
                ),
                if (orderProvider.selectedOrderType == OrderType.dineIn)
                  Text(
                    'Service 10%: Rp ${orderProvider.serviceCharge.toInt()}',
                    style: const TextStyle(fontSize: 14),
                  ),
                Text(
                  'TOTAL: Rp ${orderProvider.grandTotal.toInt()}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: orderProvider.selectedItems.isNotEmpty
                ? widget.onNext
                : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('LANJUT'),
          ),
        ],
      ),
    );
  }
}
