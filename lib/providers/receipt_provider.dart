import 'package:flutter/foundation.dart';
import '../models/receipt.dart';
import '../repositories/receipt_repository.dart';

class ReceiptProvider extends ChangeNotifier {
  final ReceiptRepository _repository = ReceiptRepository();

  List<Receipt> _receipts = [];
  List<Receipt> _favorites = [];
  List<Receipt> _searchResults = [];

  List<Receipt> get receipts => _receipts;
  List<Receipt> get favorites => _favorites;
  List<Receipt> get searchResults => _searchResults;

  Future<void> loadReceipts() async {
    _receipts = await _repository.getAllReceipts();
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    _favorites = await _repository.getFavoriteReceipts();
    notifyListeners();
  }

  Future<int> addReceipt(Receipt receipt) async {
    final id = await _repository.insertReceipt(receipt);
    await loadReceipts();
    return id;
  }

  Future<Receipt?> getReceiptById(int id) async {
    return await _repository.getReceiptById(id);
  }

  Future<List<Receipt>> getReceiptsByBrand(String brand) async {
    return await _repository.getReceiptsByBrand(brand);
  }

  Future<void> updateReceipt(Receipt receipt) async {
    await _repository.updateReceipt(receipt);
    await loadReceipts();
    await loadFavorites();
  }

  Future<void> toggleFavorite(Receipt receipt) async {
    await _repository.updateFavoriteStatus(receipt.id, !receipt.isFavorite);
    await loadReceipts();
    await loadFavorites();
  }

  Future<void> deleteReceipt(int id) async {
    await _repository.deleteReceipt(id);
    await loadReceipts();
    await loadFavorites();
  }

  Future<void> deleteReceiptsByBrand(String brand) async {
    await _repository.deleteReceiptsByBrand(brand);
    await loadReceipts();
  }

  Future<void> searchReceipts(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = await _repository.searchReceipts(query);
    }
    notifyListeners();
  }
}
