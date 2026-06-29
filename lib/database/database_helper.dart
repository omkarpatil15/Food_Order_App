import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';


class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static List<Map<String, dynamic>>? _productsCache;
  static DateTime? _lastCacheTime;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'my_database.db');
    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');
        await db.insert('users', {'username': 'abc', 'password': '123'});

        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price INTEGER NOT NULL,
            image TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE history(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customerName TEXT,
          mobileNumber TEXT,
          date TEXT,
          grandTotal INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE history_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          historyId INTEGER,
          productName TEXT,
          price INTEGER,
          quantity INTEGER,
          total INTEGER
          )
        ''');

      },
    );
  }

  Future<bool> loginUser(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  Future<int> addUser(String username, String password) async {
    final db = await database;
    return db.insert('users', {'username': username, 'password': password});
  }

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return db.query('users');
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> addProduct(String name, int price,) async {
    final db = await database;
    clearProductsCache();
    return db.insert('products', {
      'name': name,
      'price': price
      
    });
  }

  Future<int> updateProduct(int id, String name, int price,) async {
    final db = await database;
    clearProductsCache();
    return db.update(
      'products',
      {
        'name': name,
        'price': price,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    clearProductsCache();
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getProducts({bool clearCache = false}) async {
    if (!clearCache && _productsCache != null && _lastCacheTime != null) {
      if (DateTime.now().difference(_lastCacheTime!).inSeconds < 2) {
        return _productsCache!;
      }
    }
    final db = await database;
    final products = await db.query('products');
    _productsCache = products;
    _lastCacheTime = DateTime.now();
    return products;
  }

  Future<int> addHistory(String customerName,String mobileNumber,int grandTotal,String date,) async {

    final db = await database;

     return await db.insert(
          'history',
        {
         'customerName': customerName,
         'mobileNumber': mobileNumber,
         'grandTotal': grandTotal,
         'date': date,
        },
       );
  }

  Future<int> addHistoryItem(int historyId,String productName,int price,int quantity,int total,) async {

  final db = await database;

  return await db.insert(
    'history_items',
    {
      'historyId': historyId,
      'productName': productName,
      'price': price,
      'quantity': quantity,
      'total': total,
    },
    );
  }

   Future<List<Map<String, dynamic>>> getHistory() async {

    final db = await database;

    return await db.query(
       'history',
       orderBy: 'id DESC',
     );
    }

    Future<List<Map<String, dynamic>>> getHistoryItems(int historyId) async {

     final db = await database;
      return await db.query(
       'history_items',
       where: 'historyId = ?',
       whereArgs: [historyId],
      );
    }


  void clearProductsCache() {
    _productsCache = null;
    _lastCacheTime = null;
  }
}

