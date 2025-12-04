import 'package:ikan_bakar_pos/data/database/database_helper.dart';
import 'package:ikan_bakar_pos/data/models/menu_model.dart';

class MenuRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<void> addMenu(Menu menu) async {
    await _dbHelper.insert('menu', menu.toMap());
  }

  Future<void> updateMenu(Menu menu) async {
    await _dbHelper.update(
      'menu',
      menu.toMap(),
      where: 'id = ?',
      whereArgs: [menu.id],
    );
  }

  Future<void> deleteMenu(String menuId) async {
    await _dbHelper.delete('menu', where: 'id = ?', whereArgs: [menuId]);
  }

  Future<List<Menu>> getAllMenus() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'menu',
      where: 'is_available = 1',
      orderBy: 'category, name',
    );

    return maps.map((map) => Menu.fromMap(map)).toList();
  }

  Future<List<String>> getCategories() async {
    final db = await _dbHelper.database;
    final maps = await db.rawQuery(
      'SELECT DISTINCT category FROM menu WHERE is_available = 1 ORDER BY category',
    );

    return maps.map((map) => map['category'] as String).toList();
  }

  Future<List<Menu>> getMenusByCategory(String category) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'menu',
      where: 'category = ? AND is_available = 1',
      whereArgs: [category],
      orderBy: 'name',
    );

    return maps.map((map) => Menu.fromMap(map)).toList();
  }
}
