import 'package:flutter/foundation.dart';
import '../models/brand.dart';
import '../repositories/brand_repository.dart';

class BrandProvider extends ChangeNotifier {
  final BrandRepository _repository = BrandRepository();

  List<Brand> _brands = [];
  List<Brand> get brands => _brands;

  Future<void> loadBrands() async {
    _brands = await _repository.getAllBrands();
    notifyListeners();
  }

  Future<void> addBrand(String name, {String? description}) async {
    await _repository.addBrand(Brand(name: name, description: description));
    await loadBrands();
  }

  Future<void> deleteBrand(Brand brand) async {
    await _repository.deleteBrand(brand);
    await loadBrands();
  }

  Future<void> updateBrand(Brand brand) async {
    await _repository.updateBrand(brand);
    await loadBrands();
  }
}
