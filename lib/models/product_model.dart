
class ProductModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final double? discountPrice;
  final List<String> images;
  final List<String> sizes;
  final List<String> colors;
  final int stockQuantity;
  final double rating;
  final int reviewCount;
  final bool featured;
  final bool flashSale;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.images,
    required this.sizes,
    required this.colors,
    required this.stockQuantity,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.featured = false,
    this.flashSale = false,
    required this.createdAt,
  });

  int get discountPercent {
    if (discountPrice == null || discountPrice! >= price) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }

  double get displayPrice => discountPrice ?? price;

  factory ProductModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ProductModel(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      discountPrice: data['discountPrice'] != null
          ? (data['discountPrice'] as num).toDouble()
          : null,
      images: List<String>.from(data['images'] ?? []),
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<String>.from(data['colors'] ?? []),
      stockQuantity: data['stockQuantity'] ?? 0,
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      featured: data['featured'] ?? false,
      flashSale: data['flashSale'] ?? false,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'images': images,
      'sizes': sizes,
      'colors': colors,
      'stockQuantity': stockQuantity,
      'rating': rating,
      'reviewCount': reviewCount,
      'featured': featured,
      'flashSale': flashSale,
      'createdAt': createdAt,
    };
  }
}