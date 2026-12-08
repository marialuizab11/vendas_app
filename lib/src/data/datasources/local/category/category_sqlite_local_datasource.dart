import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'category_local_datasource.dart';

class CategorySqliteLocalDatasource implements CategoryLocalDatasource {
  final AppDatabase _appDatabase;

  CategorySqliteLocalDatasource([AppDatabase? appDatabase])
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  CategoryModel _fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> _toMap(CategoryModel category) {
    return {
      'id': category.id,
      'name': category.name,
    };
  }

  @override
  Future<List<CategoryModel>> getAll() async {
    final db = await _appDatabase.database;
    final maps = await db.query('categories');
    return maps.map(_fromMap).toList();
  }

  @override
  Future<void> add(CategoryModel category) async {
    final db = await _appDatabase.database;
    await db.insert(
      'categories',
      _toMap(category),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(CategoryModel category) async {
    final db = await _appDatabase.database;
    await db.update(
      'categories',
      _toMap(category),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}