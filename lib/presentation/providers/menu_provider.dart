import 'package:flutter/material.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';
import 'package:ikan_bakar_pos/data/repositories/menu_repository.dart';

class MenuProvider with ChangeNotifier {
  final MenuRepository _menuRepository = MenuRepository();

  Future<List<Menu>> getAllMenus() async {
    return await _menuRepository.getAllMenus();
  }

  Future<List<String>> getCategories() async {
    return await _menuRepository.getCategories();
  }

  Future<void> addMenu(Menu menu) async {
    await _menuRepository.addMenu(menu);
    notifyListeners();
  }

  Future<void> updateMenu(Menu menu) async {
    await _menuRepository.updateMenu(menu);
    notifyListeners();
  }

  Future<void> deleteMenu(String menuId) async {
    await _menuRepository.deleteMenu(menuId);
    notifyListeners();
  }
}
