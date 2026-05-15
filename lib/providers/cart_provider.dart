import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';

class CartProvider extends ChangeNotifier {
  static const _key = 'cart_items';

  final List<CartItemModel> _items = [];
  final _uuid = const Uuid();

  List<CartItemModel> get items        => List.unmodifiable(_items);
  int    get itemCount                  => _items.length;
  int    get totalQuantity              => _items.fold(0, (s, i) => s + i.quantity);
  double get totalAmount                => _items.fold(0, (s, i) => s + i.totalPrice);

  Future<void> loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw   = prefs.getString(_key);
      if (raw == null) return;

      final List<dynamic> jsonList = jsonDecode(raw);
      _items.clear();

      for (final itemJson in jsonList) {
        final productData = itemJson['product'] as Map<String, dynamic>;

        final product = ProductModel(
          id:            productData['id'],
          name:          productData['name'],
          category:      productData['category'],
          description:   productData['description'],
          price:         (productData['price'] as num).toDouble(),
          discountPrice: productData['discountPrice'] != null
              ? (productData['discountPrice'] as num).toDouble()
              : null,
          images:        List<String>.from(productData['images']),
          sizes:         List<String>.from(productData['sizes']),
          colors:        List<String>.from(productData['colors']),
          stockQuantity: productData['stockQuantity'],
          rating:        (productData['rating'] as num).toDouble(),
          reviewCount:   productData['reviewCount'],
          featured:      productData['featured'],
          flashSale:     productData['flashSale'],
          createdAt:     DateTime.parse(productData['createdAt']),
        );

        _items.add(CartItemModel(
          id:            itemJson['id'],
          product:       product,
          quantity:      itemJson['quantity'],
          selectedSize:  itemJson['selectedSize'],
          selectedColor: itemJson['selectedColor'],
        ));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Cart load error: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _items.map((item) => {
        'id':            item.id,
        'quantity':      item.quantity,
        'selectedSize':  item.selectedSize,
        'selectedColor': item.selectedColor,
        'product': {
          'id':            item.product.id,
          'name':          item.product.name,
          'category':      item.product.category,
          'description':   item.product.description,
          'price':         item.product.price,
          'discountPrice': item.product.discountPrice,
          'images':        item.product.images,
          'sizes':         item.product.sizes,
          'colors':        item.product.colors,
          'stockQuantity': item.product.stockQuantity,
          'rating':        item.product.rating,
          'reviewCount':   item.product.reviewCount,
          'featured':      item.product.featured,
          'flashSale':     item.product.flashSale,
          'createdAt':     item.product.createdAt.toIso8601String(),
        },
      }).toList();
      await prefs.setString(_key, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Cart save error: $e');
    }
  }

  void addItem({
    required ProductModel product,
    required String size,
    required String color,
    int quantity = 1,
  }) {
    final idx = _items.indexWhere((i) =>
    i.product.id == product.id &&
        i.selectedSize == size &&
        i.selectedColor == color);

    if (idx >= 0) {
      _items[idx].quantity += quantity;
    } else {
      _items.add(CartItemModel(
        id: _uuid.v4(),
        product: product,
        quantity: quantity,
        selectedSize: size,
        selectedColor: color,
      ));
    }
    notifyListeners();
    _saveToPrefs();
  }

  void increaseQuantity(String cartItemId) {
    final idx = _items.indexWhere((i) => i.id == cartItemId);
    if (idx >= 0) {
      _items[idx].quantity++;
      notifyListeners();
      _saveToPrefs();
    }
  }

  void decreaseQuantity(String cartItemId) {
    final idx = _items.indexWhere((i) => i.id == cartItemId);
    if (idx >= 0) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
      _saveToPrefs();
    }
  }

  void removeItem(String cartItemId) {
    _items.removeWhere((i) => i.id == cartItemId);
    notifyListeners();
    _saveToPrefs();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveToPrefs();
  }
}