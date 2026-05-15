import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

Future<void> seedFirestoreData() async {
  final db = FirebaseFirestore.instance;

  final products = [
    {
      'name': 'Áo Blazer Nữ Cổ Vest',
      'category': 'Women',
      'description':
      'Áo blazer thiết kế hiện đại, chất liệu cao cấp, form dáng thanh lịch. '
          'Phù hợp đi làm, dự tiệc hoặc dạo phố.',
      'price': 850000.0,
      'discountPrice': 650000.0,
      'images': [
        'https://images.unsplash.com/photo-1594938298603-c8148c4b4edd?w=600&q=80',
        'https://images.unsplash.com/photo-1551803091-e20673f15770?w=600&q=80',
      ],
      'sizes': ['XS', 'S', 'M', 'L', 'XL'],
      'colors': ['000000', 'FFFFFF', 'C8A882'],
      'stockQuantity': 50,
      'rating': 4.8,
      'reviewCount': 124,
      'featured': true,
      'flashSale': false,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Quần Jeans Nam Slim Fit',
      'category': 'Men',
      'description':
      'Quần jeans form slim fit, vải denim co giãn 4 chiều, thoáng mát. '
          'Phù hợp nhiều phong cách từ casual đến smart casual.',
      'price': 650000.0,
      'discountPrice': null,
      'images': [
        'https://images.unsplash.com/photo-1542272604-787c3835535d?w=600&q=80',
        'https://images.unsplash.com/photo-1555689502-c4b22d76c56f?w=600&q=80',
      ],
      'sizes': ['28', '30', '32', '34', '36'],
      'colors': ['1565C0', '212121'],
      'stockQuantity': 100,
      'rating': 4.5,
      'reviewCount': 89,
      'featured': true,
      'flashSale': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Váy Midi Hoa Nhí',
      'category': 'Women',
      'description':
      'Váy midi họa tiết hoa nhí nhẹ nhàng, chất liệu voan mềm mại. '
          'Thiết kế cổ V tinh tế, tôn dáng người mặc.',
      'price': 520000.0,
      'discountPrice': 390000.0,
      'images': [
        'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600&q=80',
        'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=600&q=80',
      ],
      'sizes': ['XS', 'S', 'M', 'L'],
      'colors': ['F8BBD0', 'FFFFFF', 'E8F5E9'],
      'stockQuantity': 35,
      'rating': 4.9,
      'reviewCount': 203,
      'featured': true,
      'flashSale': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Áo Thun Nam Basic',
      'category': 'Men',
      'description':
      'Áo thun cổ tròn basic, chất cotton 100% mềm mại thoáng mát. '
          'Nhiều màu sắc, dễ phối đồ hàng ngày.',
      'price': 199000.0,
      'discountPrice': null,
      'images': [
        'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600&q=80',
        'https://images.unsplash.com/photo-1562157873-818bc0726f68?w=600&q=80',
      ],
      'sizes': ['S', 'M', 'L', 'XL', 'XXL'],
      'colors': ['FFFFFF', '000000', '1565C0', 'C62828'],
      'stockQuantity': 200,
      'rating': 4.3,
      'reviewCount': 512,
      'featured': false,
      'flashSale': false,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Túi Xách Da PU Nữ',
      'category': 'Bags',
      'description':
      'Túi xách da PU cao cấp, nhiều ngăn tiện dụng. '
          'Thiết kế tối giản, sang trọng, phù hợp đi làm và dạo phố.',
      'price': 450000.0,
      'discountPrice': 320000.0,
      'images': [
        'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600&q=80',
        'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=600&q=80',
      ],
      'sizes': ['One Size'],
      'colors': ['8B4513', '000000', 'F5F5DC'],
      'stockQuantity': 30,
      'rating': 4.7,
      'reviewCount': 67,
      'featured': false,
      'flashSale': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Bộ Đồ Trẻ Em Hoạt Hình',
      'category': 'Children',
      'description':
      'Bộ đồ trẻ em in họa tiết hoạt hình dễ thương. '
          'Chất cotton mềm mại, an toàn cho da nhạy cảm của bé.',
      'price': 280000.0,
      'discountPrice': 220000.0,
      'images': [
        'https://images.unsplash.com/photo-1519457431-44ccd64a579b?w=600&q=80',
      ],
      'sizes': ['2T', '3T', '4T', '5T', '6T'],
      'colors': ['FFE0B2', 'E1F5FE', 'F3E5F5'],
      'stockQuantity': 80,
      'rating': 4.6,
      'reviewCount': 95,
      'featured': false,
      'flashSale': false,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Khăn Lụa Họa Tiết',
      'category': 'Scarves',
      'description':
      'Khăn lụa mềm mại với họa tiết nghệ thuật độc đáo. '
          'Dùng quàng cổ, buộc tóc hoặc trang trí túi xách.',
      'price': 350000.0,
      'discountPrice': null,
      'images': [
        'https://images.unsplash.com/photo-1601924994987-69e26d50dc26?w=600&q=80',
      ],
      'sizes': ['One Size'],
      'colors': ['E91E63', '9C27B0', '3F51B5'],
      'stockQuantity': 45,
      'rating': 4.4,
      'reviewCount': 38,
      'featured': false,
      'flashSale': false,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'name': 'Son Môi Lì Cao Cấp',
      'category': 'Beauty',
      'description':
      'Son môi lì với công thức dưỡng môi, màu sắc tươi sáng bền màu cả ngày. '
          'Không gây khô môi, an toàn cho da.',
      'price': 180000.0,
      'discountPrice': 140000.0,
      'images': [
        'https://images.unsplash.com/photo-1586495777744-4e6232a70af4?w=600&q=80',
      ],
      'sizes': ['One Size'],
      'colors': ['C62828', 'AD1457', 'FF7043'],
      'stockQuantity': 150,
      'rating': 4.8,
      'reviewCount': 320,
      'featured': true,
      'flashSale': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
  ];

  for (final p in products) {
    await db.collection('products').add(p);
    debugPrint('✅ Đã thêm: ${p['name']}');
  }

  debugPrint('🎉 Seed data hoàn tất! ${products.length} sản phẩm.');
}