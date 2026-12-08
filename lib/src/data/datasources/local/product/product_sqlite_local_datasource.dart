import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'product_local_datasource.dart';

class ProductSqliteLocalDatasource implements ProductLocalDatasource {
  final AppDatabase _appDatabase;

  ProductSqliteLocalDatasource([AppDatabase? appDatabase])
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  ProductModel _fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['image_url'] as String,
      category: map['category'] as String,
      isFavorite: (map['is_favorite'] as int) == 1,
    );
  }

  Map<String, dynamic> _toMap(ProductModel product) {
    return {
      'id': product.id,
      'name': product.name,
      'price': product.price,
      'image_url': product.imageUrl,
      'category': product.category,
      'is_favorite': product.isFavorite ? 1 : 0,
    };
  }

  @override
  Future<List<ProductModel>> getAll() async {
    final db = await _appDatabase.database;
    final maps = await db.query('products');
    return maps.map(_fromMap).toList();
  }

  @override
  Future<void> add(ProductModel product) async {
    final db = await _appDatabase.database;
    await db.insert(
      'products',
      _toMap(product),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(ProductModel product) async {
    final db = await _appDatabase.database;
    await db.update(
      'products',
      _toMap(product),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}