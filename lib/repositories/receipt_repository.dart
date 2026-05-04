import 'package:sqflite/sqflite.dart';
import '../db/database_helper.dart';
import '../models/receipt.dart';

class ReceiptRepository {
  final _db = DatabaseHelper.instance;

  Future<int> insertReceipt(Receipt receipt) async {
    final db = await _db.database;
    return await db.insert('receipts', receipt.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Receipt>> getAllReceipts() async {
    final db = await _db.database;
    final maps = await db.query('receipts', orderBy: 'date DESC');
    return maps.map(Receipt.fromMap).toList();
  }

  Future<Receipt?> getReceiptById(int id) async {
    final db = await _db.database;
    final maps = await db.query('receipts',
        where: 'id = ?', whereArgs: [id], limit: 1);
    if (maps.isEmpty) return null;
    return Receipt.fromMap(maps.first);
  }

  Future<List<Receipt>> getReceiptsByBrand(String brand) async {
    final db = await _db.database;
    final maps = await db.query('receipts',
        where: 'brand = ?', whereArgs: [brand], orderBy: 'date DESC');
    return maps.map(Receipt.fromMap).toList();
  }

  Future<List<Receipt>> getReceiptsByCategory(String category) async {
    final db = await _db.database;
    final maps = await db.query('receipts',
        where: 'category = ?', whereArgs: [category], orderBy: 'date DESC');
    return maps.map(Receipt.fromMap).toList();
  }

  Future<List<Receipt>> getReceiptsByDateRange(
      String startDate, String endDate) async {
    final db = await _db.database;
    final maps = await db.query('receipts',
        where: 'date BETWEEN ? AND ?',
        whereArgs: [startDate, endDate],
        orderBy: 'date DESC');
    return maps.map(Receipt.fromMap).toList();
  }

  Future<List<Receipt>> searchReceipts(String query) async {
    final db = await _db.database;
    final q = '%${query.toLowerCase()}%';
    final maps = await db.rawQuery('''
      SELECT * FROM receipts
      WHERE
        LOWER(COALESCE(name, '')) LIKE ? OR
        LOWER(brand) LIKE ? OR
        LOWER(store) LIKE ? OR
        LOWER(storeAddress) LIKE ? OR
        LOWER(category) LIKE ? OR
        LOWER(notes) LIKE ? OR
        LOWER(date) LIKE ? OR
        LOWER(purchaseDate) LIKE ? OR
        CAST(amount AS TEXT) LIKE ? OR
        CAST(totalPrice AS TEXT) LIKE ?
      ORDER BY date DESC
    ''', List.filled(10, q));
    return maps.map(Receipt.fromMap).toList();
  }

  Future<List<Receipt>> getFavoriteReceipts() async {
    final db = await _db.database;
    final maps =
        await db.query('receipts', where: 'isFavorite = 1', orderBy: 'date DESC');
    return maps.map(Receipt.fromMap).toList();
  }

  Future<void> updateReceipt(Receipt receipt) async {
    final db = await _db.database;
    await db.update('receipts', receipt.toMap(),
        where: 'id = ?', whereArgs: [receipt.id]);
  }

  Future<void> updateFavoriteStatus(int id, bool isFavorite) async {
    final db = await _db.database;
    await db.update('receipts', {'isFavorite': isFavorite ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteReceipt(int id) async {
    final db = await _db.database;
    await db.delete('receipts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteReceiptsByBrand(String brand) async {
    final db = await _db.database;
    await db.delete('receipts', where: 'brand = ?', whereArgs: [brand]);
  }
}
