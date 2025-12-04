import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';
import 'package:ikan_bakar_pos/presentation/providers/menu_provider.dart';
import 'package:ikan_bakar_pos/presentation/widgets/admin/menu_form_dialog.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  List<String> _categories = ['Semua'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final categories = await menuProvider.getCategories();

    setState(() {
      _categories = ['Semua', ...categories];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Menu')),
      body: Column(
        children: [
          // Search and Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Cari menu...',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        // Trigger search
                      },
                    ),
                  ),
                  onChanged: (value) {
                    // Trigger search
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Menu List
          Expanded(
            child: FutureBuilder<List<Menu>>(
              future: Provider.of<MenuProvider>(
                context,
                listen: false,
              ).getAllMenus(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text('Belum ada menu'),
                        SizedBox(height: 8),
                        Text('Tambahkan menu pertama Anda'),
                      ],
                    ),
                  );
                }

                List<Menu> filteredMenus = snapshot.data!;

                // Filter by category
                if (_selectedCategory != 'Semua') {
                  filteredMenus = filteredMenus
                      .where((menu) => menu.category == _selectedCategory)
                      .toList();
                }

                // Filter by search
                if (_searchController.text.isNotEmpty) {
                  final searchTerm = _searchController.text.toLowerCase();
                  filteredMenus = filteredMenus
                      .where(
                        (menu) => menu.name.toLowerCase().contains(searchTerm),
                      )
                      .toList();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredMenus.length,
                  itemBuilder: (context, index) {
                    final menu = filteredMenus[index];
                    return _buildMenuItemCard(menu);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddMenuDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMenuItemCard(Menu menu) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: menu.isAvailable
              ? Colors.green.shade100
              : Colors.grey.shade200,
          child: Icon(
            menu.isAvailable ? Icons.check : Icons.close,
            color: menu.isAvailable ? Colors.green : Colors.grey,
          ),
        ),
        title: Text(menu.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(menu.category), Text(menu.formattedPrice)],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _showEditMenuDialog(menu),
            ),
            IconButton(
              icon: Icon(
                menu.isAvailable ? Icons.toggle_on : Icons.toggle_off,
                color: menu.isAvailable ? Colors.green : Colors.grey,
                size: 30,
              ),
              onPressed: () => _toggleMenuAvailability(menu),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddMenuDialog() {
    showDialog(
      context: context,
      builder: (context) => MenuFormDialog(
        onSave: (menu) async {
          final menuProvider = Provider.of<MenuProvider>(
            context,
            listen: false,
          );
          await menuProvider.addMenu(menu);
          setState(() {});
        },
      ),
    );
  }

  void _showEditMenuDialog(Menu menu) {
    showDialog(
      context: context,
      builder: (context) => MenuFormDialog(
        menu: menu,
        onSave: (updatedMenu) async {
          final menuProvider = Provider.of<MenuProvider>(
            context,
            listen: false,
          );
          await menuProvider.updateMenu(updatedMenu);
          setState(() {});
        },
      ),
    );
  }

  Future<void> _toggleMenuAvailability(Menu menu) async {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final updatedMenu = Menu(
      id: menu.id,
      name: menu.name,
      category: menu.category,
      price: menu.price,
      isAvailable: !menu.isAvailable,
    );

    await menuProvider.updateMenu(updatedMenu);
    setState(() {});
  }
}
