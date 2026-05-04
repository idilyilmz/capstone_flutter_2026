import 'package:sqflite/sqflite.dart';
import '../db/database_helper.dart';
import '../models/brand.dart';

class BrandRepository {
  final _db = DatabaseHelper.instance;

  Future<void> addBrand(Brand brand) async {
    final db = await _db.database;
    await db.insert('brands', brand.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Brand>> getAllBrands() async {
    final db = await _db.database;
    final maps = await db.query('brands');
    return maps.map(Brand.fromMap).toList();
  }

  Future<Brand?> getBrandByName(String name) async {
    final db = await _db.database;
    final maps = await db.query('brands',
        where: 'name = ?', whereArgs: [name], limit: 1);
    if (maps.isEmpty) return null;
    return Brand.fromMap(maps.first);
  }

  Future<void> updateBrand(Brand brand) async {
    final db = await _db.database;
    await db.update('brands', brand.toMap(),
        where: 'id = ?', whereArgs: [brand.id]);
  }

  Future<void> deleteBrand(Brand brand) async {
    final db = await _db.database;
    await db.delete('brands', where: 'id = ?', whereArgs: [brand.id]);
    await db.delete('receipts', where: 'brand = ?', whereArgs: [brand.name]);
  }
}
