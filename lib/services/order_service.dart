import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:uuid/uuid.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  Future<String> createOrder({
    required String userId,
    required List<CartItemModel> items,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
    String? couponCode,
    double discount = 0,
  }) async {
    final orderId = _uuid.v4();

    final order = OrderModel(
      id:              orderId,
      userId:          userId,
      items:           items,
      totalAmount:     totalAmount,
      shippingAddress: shippingAddress,
      paymentMethod:   paymentMethod,
      createdAt:       DateTime.now(),
      couponCode:      couponCode,
      discount:        discount,
    );

    await _db.collection('orders').doc(orderId).set({
      ...order.toFirestore(),
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });

    return orderId;
  }

  Future<List<OrderModel>> getUserOrders(String userId) async {
    try {
      final snap = await _db
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .get();

      final orders = snap.docs.map((doc) {
        final data = doc.data();

        DateTime createdAt;
        try {
          final ts = data['createdAt'];
          if (ts is Timestamp) {
            createdAt = ts.toDate();
          } else {
            createdAt = DateTime.now();
          }
        } catch (_) {
          createdAt = DateTime.now();
        }

        return OrderModel(
          id:              doc.id,
          userId:          data['userId'] ?? '',
          items:           [],
          totalAmount:     (data['totalAmount'] as num?)?.toDouble() ?? 0,
          shippingAddress: data['shippingAddress'] ?? '',
          paymentMethod:   data['paymentMethod'] ?? '',
          status:          OrderStatus.values.firstWhere(
                (s) => s.name == (data['status'] ?? 'processing'),
            orElse: () => OrderStatus.processing,
          ),
          createdAt: createdAt,
          couponCode: data['couponCode'],
          discount:  (data['discount'] as num?)?.toDouble() ?? 0,
        );
      }).toList();

      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    } catch (e) {
      debugPrint('Error getting orders: $e');
      return [];
    }
  }
}