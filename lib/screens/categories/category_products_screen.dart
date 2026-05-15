import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String category;
  final Color color;

  const CategoryProductsScreen({
    super.key,
    required this.category,
    required this.color,
  });

  @override
  State<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends State<CategoryProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().selectCategory(widget.category);
    });
  }

  @override
  void dispose() {
    context.read<ProductProvider>().selectCategory(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products =
        context.watch<ProductProvider>().categoryProducts;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: widget.color,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: products.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Chưa có sản phẩm trong danh mục này',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemCount: products.length,
        itemBuilder: (_, i) =>
            ProductCard(product: products[i], isGrid: true),
      ),
    );
  }
}