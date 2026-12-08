import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientSqliteLocalDatasource implements ClientLocalDatasource {
  final AppDatabase _appDatabase;

  ClientSqliteLocalDatasource([AppDatabase? appDatabase])
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  ClientModel _fromMap(Map<String, dynamic> map) {
    return ClientModel(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
    );
  }

  Map<String, dynamic> _toMap(ClientModel client) {
    return {
      'id': client.id,
      'name': client.name,
      'email': client.email,
      'phone': client.phone,
    };
  }

  @override
  Future<List<ClientModel>> getAll() async {
    final db = await _appDatabase.database;
    final maps = await db.query('clients');
    return maps.map(_fromMap).toList();
  }

  @override
  Future<void> add(ClientModel client) async {
    final db = await _appDatabase.database;
    await db.insert(
      'clients',
      _toMap(client),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(ClientModel client) async {
    final db = await _appDatabase.database;
    await db.update(
      'clients',
      _toMap(client),
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}