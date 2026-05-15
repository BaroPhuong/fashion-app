import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item_model.dart';

enum OrderStatus { processing, shipping, delivered, cancelled }

class OrderModel {
  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double totalAmount;
  final String shippingAddress;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final String? couponCode;
  final double discount;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
    this.status = OrderStatus.processing,
    required this.createdAt,
    this.couponCode,
    this.discount = 0,
  });

  String get statusText {
    switch (status) {
      case OrderStatus.processing: return 'Đang xử lý';
      case OrderStatus.shipping:   return 'Đang giao';
      case OrderStatus.delivered:  return 'Đã giao';
      case OrderStatus.cancelled:  return 'Đã hủy';
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId':          userId,
      'totalAmount':     totalAmount,
      'shippingAddress': shippingAddress,
      'paymentMethod':   paymentMethod,
      'status':          status.name,
      'createdAt':       Timestamp.fromDate(createdAt),
      'couponCode':      couponCode,
      'discount':        discount,
      'items':           items.map((e) => e.toMap()).toList(),
    };
  }
}