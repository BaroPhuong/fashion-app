import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class WishlistProvider extends ChangeNotifier {
  static const _key = 'wishlist_items';

  final List<ProductModel> _items = [];

  List<ProductModel> get items  => List.unmodifiable(_items);
  int get itemCount              => _items.length;

  bool isWishlisted(String productId) => _items.any((p) => p.id == productId);

  Future<void> loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw   = prefs.getString(_key);
      if (raw == null) return;

      final List<dynamic> jsonList = jsonDecode(raw);
      _items.clear();

      for (final data in jsonList) {
        _items.add(ProductModel(
          id:            data['id'],
          name:          data['name'],
          category:      data['category'],
          description:   data['description'],
          price:         (data['price'] as num).toDouble(),
          discountPrice: data['discountPrice'] != null
              ? (data['discountPrice'] as num).toDouble()
              : null,
          images:        List<String>.from(data['images']),
          sizes:         List<String>.from(data['sizes']),
          colors:        List<String>.from(data['colors']),
          stockQuantity: data['stockQuantity'],
          rating:        (data['rating'] as num).toDouble(),
          reviewCount:   data['reviewCount'],
          featured:      data['featured'],
          flashSale:     data['flashSale'],
          createdAt:     DateTime.parse(data['createdAt']),
        ));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Wishlist load error: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _items.map((p) => {
        'id':            p.id,
        'name':          p.name,
        'category':      p.category,
        'description':   p.description,
        'price':         p.price,
        'discountPrice': p.discountPrice,
        'images':        p.images,
        'sizes':         p.sizes,
        'colors':        p.colors,
        'stockQuantity': p.stockQuantity,
        'rating':        p.rating,
        'reviewCount':   p.reviewCount,
        'featured':      p.featured,
        'flashSale':     p.flashSale,
        'createdAt':     p.createdAt.toIso8601String(),
      }).toList();
      await prefs.setString(_key, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Wishlist save error: $e');
    }
  }

  void toggleWishlist(ProductModel product) {
    final idx = _items.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      _items.removeAt(idx);
    } else {
      _items.add(product);
    }
    notifyListeners();
    _saveToPrefs();
  }

  void removeItem(String productId) {
    _items.removeWhere((p) => p.id == productId);
    notifyListeners();
    _saveToPrefs();
  }
}