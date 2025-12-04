import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/data/models/order_model.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';
import 'package:ikan_bakar_pos/presentation/providers/order_provider.dart';
import 'package:ikan_bakar_pos/data/repositories/menu_repository.dart';

class AddItemScreen extends StatefulWidget {
  final Order order;

  const AddItemScreen({super.key, required this.order});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final MenuRepository _menuRepository = MenuRepository();
  final TextEditingController _notesController = TextEditingController();

  List<Menu> _allMenus = [];
  List<String> _categories = [];
  Map<String, List<Menu>> _menusByCategory = {};
  Map<String, int> _selectedQuantities = {};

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
    return Scaffold(
      appBar: AppBar(title: Text('Tambah Item - ${widget.order.orderNumber}')),
      body: Column(
        children: [
          // Selected Items Summary
          if (_selectedQuantities.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade100,
              child: Row(
                children: [
                  const Icon(Icons.shopping_cart_checkout),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedQuantities.length} item dipilih',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    'Total: ${_calculateTotal()}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),

          // Notes
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Catatan untuk semua item (opsional)',
                hintText: 'Contoh: Pedas, Bumbu lebih, dll',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ),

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
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        children: menus.map((menu) {
                          return _buildMenuItem(menu);
                        }).toList(),
                      );
                    },
                  ),
          ),

          // Add Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedQuantities.isNotEmpty ? _addItems : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                ),
                child: const Text(
                  'TAMBAH KE ORDER',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(Menu menu) {
    final quantity = _selectedQuantities[menu.id] ?? 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text(menu.name),
        subtitle: Text(menu.formattedPrice),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: quantity > 0
                  ? () {
                      setState(() {
                        if (quantity == 1) {
                          _selectedQuantities.remove(menu.id);
                        } else {
                          _selectedQuantities[menu.id] = quantity - 1;
                        }
                      });
                    }
                  : null,
            ),
            Container(
              width: 30,
              alignment: Alignment.center,
              child: Text(quantity > 0 ? '$quantity' : ''),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  _selectedQuantities[menu.id] = quantity + 1;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  String _calculateTotal() {
    double total = 0;

    for (var entry in _selectedQuantities.entries) {
      final menuId = entry.key;
      final quantity = entry.value;

      final menu = _allMenus.firstWhere((m) => m.id == menuId);
      total += menu.price * quantity;
    }

    return 'Rp ${total.toInt()}';
  }

  Future<void> _addItems() async {
    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final notes = _notesController.text.trim();

      for (var entry in _selectedQuantities.entries) {
        await orderProvider.addItemToOrder(
          orderId: widget.order.id,
          menuId: entry.key,
          quantity: entry.value,
          notes: notes.isNotEmpty ? notes : null,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item berhasil ditambahkan'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
}
