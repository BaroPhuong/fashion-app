import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import 'category_products_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const List<Map<String, dynamic>> categories = [
    {
      'name': 'Women',
      'nameVi': 'Thời trang nữ',
      'icon': Icons.woman_outlined,
      'color': Color(0xFFFF6B9D),
      'bgColor': Color(0xFFFFF0F5),
    },
    {
      'name': 'Men',
      'nameVi': 'Thời trang nam',
      'icon': Icons.man_outlined,
      'color': Color(0xFF4A90D9),
      'bgColor': Color(0xFFF0F6FF),
    },
    {
      'name': 'Children',
      'nameVi': 'Trẻ em',
      'icon': Icons.child_care_outlined,
      'color': Color(0xFFFFB347),
      'bgColor': Color(0xFFFFF8EE),
    },
    {
      'name': 'Gifts',
      'nameVi': 'Quà tặng',
      'icon': Icons.card_giftcard_outlined,
      'color': Color(0xFF7E57C2),
      'bgColor': Color(0xFFF5F0FF),
    },
    {
      'name': 'Scarves',
      'nameVi': 'Khăn & Phụ kiện',
      'icon': Icons.dry_cleaning_outlined,
      'color': Color(0xFF26C6DA),
      'bgColor': Color(0xFFF0FAFB),
    },
    {
      'name': 'Bags',
      'nameVi': 'Túi xách',
      'icon': Icons.shopping_bag_outlined,
      'color': Color(0xFFEF5350),
      'bgColor': Color(0xFFFFF0F0),
    },
    {
      'name': 'Beauty',
      'nameVi': 'Làm đẹp',
      'icon': Icons.face_retouching_natural_outlined,
      'color': Color(0xFFAB47BC),
      'bgColor': Color(0xFFFBF0FF),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text('Danh mục',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (_, i) {
          final cat = categories[i];
          final color = cat['color'] as Color;
          final bgColor = cat['bgColor'] as Color;

          final count = products.allProducts
              .where((p) => p.category == cat['name'])
              .length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryProductsScreen(
                    category: cat['name'],
                    color: color,
                  ),
                ),
              ),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(cat['icon'] as IconData,
                          color: color, size: 30),
                    ),
                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat['nameVi'],
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            count > 0
                                ? '$count sản phẩm'
                                : 'Chưa có sản phẩm',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_forward_ios,
                          size: 14, color: color),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}