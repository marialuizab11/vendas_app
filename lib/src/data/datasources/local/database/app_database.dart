import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'vendas_app.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE clients (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        image_url TEXT NOT NULL,
        category TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        client_id TEXT NOT NULL,
        client_name TEXT NOT NULL,
        client_email TEXT NOT NULL,
        client_phone TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        product_price REAL NOT NULL,
        product_image_url TEXT NOT NULL,
        product_category TEXT NOT NULL,
        product_is_favorite INTEGER NOT NULL DEFAULT 0,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    const uuid = Uuid();

    final categories = ['Informática', 'Móveis', 'Geral'];
    for (final name in categories) {
      await db.insert('categories', {'id': uuid.v4(), 'name': name});
    }

    final clients = [
      {
        'id': uuid.v4(),
        'name': 'João Silva',
        'email': 'joao.silva@example.com',
        'phone': '11999999999',
      },
      {
        'id': uuid.v4(),
        'name': 'Maria Souza',
        'email': 'maria.souza@example.com',
        'phone': '21988888888',
      },
    ];
    for (final client in clients) {
      await db.insert('clients', client);
    }

    final products = [
      {
        'id': uuid.v4(),
        'name': 'Notebook',
        'price': 2500.0,
        'image_url':
            'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
        'is_favorite': 0,
      },
      {
        'id': uuid.v4(),
        'name': 'Cadeira',
        'price': 80.0,
        'image_url':
            'https://images.unsplash.com/photo-1505843490538-5133c6c7d0e1?q=80&w=600&auto=format&fit=crop',
        'category': 'Móveis',
        'is_favorite': 0,
      },
      {
        'id': uuid.v4(),
        'name': 'Teclado Mecânico',
        'price': 150.0,
        'image_url':
            'https://images.unsplash.com/photo-1595225476474-87563907a212?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
        'is_favorite': 0,
      },
      {
        'id': uuid.v4(),
        'name': 'Monitor 24" Full HD',
        'price': 500.0,
        'image_url':
            'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
        'is_favorite': 0,
      },
      {
        'id': uuid.v4(),
        'name': 'Mouse Sem Fio',
        'price': 50.0,
        'image_url':
            'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?q=80&w=600&auto=format&fit=crop',
        'category': 'Informática',
        'is_favorite': 0,
      },
    ];
    for (final product in products) {
      await db.insert('products', product);
    }
  }
}