import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _products => _db.collection('products');

  ProductModel _fromDoc(DocumentSnapshot doc) =>
      ProductModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);

  Future<List<ProductModel>> getAllProducts() async {
    final snap = await _products.orderBy('createdAt', descending: true).get();
    return snap.docs.map(_fromDoc).toList();
  }

  Future<List<ProductModel>> getByCategory(String category) async {
    final snap = await _products.where('category', isEqualTo: category).get();
    return snap.docs.map(_fromDoc).toList();
  }

  Future<List<ProductModel>> getFeatured() async {
    final snap = await _products.where('featured', isEqualTo: true).limit(10).get();
    return snap.docs.map(_fromDoc).toList();
  }

  Future<List<ProductModel>> getFlashSale() async {
    final snap = await _products.where('flashSale', isEqualTo: true).limit(10).get();
    return snap.docs.map(_fromDoc).toList();
  }

  Future<List<ReviewModel>> getReviews(String productId) async {
    final snap = await _db
        .collection('products')
        .doc(productId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => ReviewModel.fromFirestore(d.data(), d.id)).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    final batch = _db.batch();

    final reviewRef = _db
        .collection('products')
        .doc(review.productId)
        .collection('reviews')
        .doc(); // Auto ID

    batch.set(reviewRef, review.toFirestore());

    await _db.runTransaction((transaction) async {
      final productRef = _db.collection('products').doc(review.productId);
      final productSnap = await transaction.get(productRef);

      if (!productSnap.exists) return;

      final data        = productSnap.data() as Map<String, dynamic>;
      final oldRating   = (data['rating'] ?? 0.0) as double;
      final oldCount    = (data['reviewCount'] ?? 0) as int;

      final newCount  = oldCount + 1;
      final newRating = ((oldRating * oldCount) + review.rating) / newCount;

      transaction.update(productRef, {
        'rating':      double.parse(newRating.toStringAsFixed(1)),
        'reviewCount': newCount,
      });

      transaction.set(reviewRef, review.toFirestore());
    });
  }
}