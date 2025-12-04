import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'tables.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ikan_bakar.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute(TableQueries.createMenuTable);
    await db.execute(TableQueries.createOrdersTable);
    await db.execute(TableQueries.createOrderItemsTable);
    await db.execute(TableQueries.createPaymentsTable);

    // Insert default menu items
    await _insertDefaultMenu(db);
  }

  Future<void> _insertDefaultMenu(Database db) async {
    final defaultMenu = [
      {
        'id': '1',
        'name': 'Gurame Bakar',
        'category': 'Ikan Bakar',
        'price': 60000,
        'is_available': 1,
      },
      {
        'id': '2',
        'name': 'Nila Bakar',
        'category': 'Ikan Bakar',
        'price': 45000,
        'is_available': 1,
      },
      {
        'id': '3',
        'name': 'Nasi Putih',
        'category': 'Tambahan',
        'price': 5000,
        'is_available': 1,
      },
      {
        'id': '4',
        'name': 'Es Teh',
        'category': 'Minuman',
        'price': 5000,
        'is_available': 1,
      },
    ];

    for (var menu in defaultMenu) {
      await db.insert('menu', menu);
    }
  }

  // Generic CRUD methods
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    final db = await database;
    return await db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> data, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
