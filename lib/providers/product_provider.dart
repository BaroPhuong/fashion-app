import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<ProductModel> _allProducts      = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _flashSaleProducts = [];
  List<ProductModel> _searchResults    = [];
  String? _selectedCategory;
  bool _isLoading = false;

  List<ProductModel> get allProducts       => _allProducts;
  List<ProductModel> get featuredProducts  => _featuredProducts;
  List<ProductModel> get flashSaleProducts => _flashSaleProducts;
  List<ProductModel> get searchResults     => _searchResults;
  bool get isLoading => _isLoading;

  List<ProductModel> get newArrivals => _allProducts.take(10).toList();

  List<ProductModel> get categoryProducts {
    if (_selectedCategory == null) return _allProducts;
    return _allProducts
        .where((p) => p.category == _selectedCategory)
        .toList();
  }

  Future<void> loadHomeData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _service.getAllProducts(),
        _service.getFeatured(),
        _service.getFlashSale(),
      ]);
      _allProducts       = results[0];
      _featuredProducts  = results[1];
      _flashSaleProducts = results[2];
    } catch (e) {
      debugPrint('Error loading home data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchProducts(String query) {
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = _allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void selectCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }
}