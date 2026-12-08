import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/database/app_database.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderSqliteLocalDatasource implements OrderLocalDatasource {
  final AppDatabase _appDatabase;

  OrderSqliteLocalDatasource([AppDatabase? appDatabase])
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  Map<String, dynamic> _orderToMap(OrderModel order) {
    return {
      'id': order.id,
      'client_id': order.client.id,
      'client_name': order.client.name,
      'client_email': order.client.email,
      'client_phone': order.client.phone,
      'date': order.date.toIso8601String(),
    };
  }

  Map<String, dynamic> _itemToMap(String orderId, OrderItem item) {
    return {
      'order_id': orderId,
      'product_id': item.product.id,
      'product_name': item.product.name,
      'product_price': item.product.price,
      'product_image_url': item.product.imageUrl,
      'product_category': item.product.category,
      'product_is_favorite': item.product.isFavorite ? 1 : 0,
      'quantity': item.quantity,
    };
  }

  OrderItem _itemFromMap(Map<String, dynamic> map) {
    return OrderItem(
      product: ProductModel(
        id: map['product_id'] as String,
        name: map['product_name'] as String,
        price: (map['product_price'] as num).toDouble(),
        imageUrl: map['product_image_url'] as String,
        category: map['product_category'] as String,
        isFavorite: (map['product_is_favorite'] as int) == 1,
      ),
      quantity: map['quantity'] as int,
    );
  }

  @override
  Future<List<OrderModel>> getAll() async {
    final db = await _appDatabase.database;
    final orderMaps = await db.query('orders', orderBy: 'date DESC');

    final orders = <OrderModel>[];
    for (final orderMap in orderMaps) {
      final orderId = orderMap['id'] as String;
      final itemMaps = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );

      final client = ClientModel(
        id: orderMap['client_id'] as String,
        name: orderMap['client_name'] as String,
        email: orderMap['client_email'] as String,
        phone: orderMap['client_phone'] as String,
      );

      orders.add(
        OrderModel(
          id: orderId,
          client: client,
          items: itemMaps.map(_itemFromMap).toList(),
          date: DateTime.parse(orderMap['date'] as String),
        ),
      );
    }

    return orders;
  }

  @override
  Future<void> add(OrderModel order) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.insert(
        'orders',
        _orderToMap(order),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final item in order.items) {
        await txn.insert('order_items', _itemToMap(order.id, item));
      }
    });
  }

  @override
  Future<void> update(OrderModel order) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.update(
        'orders',
        _orderToMap(order),
        where: 'id = ?',
        whereArgs: [order.id],
      );
      await txn.delete(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );
      for (final item in order.items) {
        await txn.insert('order_items', _itemToMap(order.id, item));
      }
    });
  }

  @override
  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}