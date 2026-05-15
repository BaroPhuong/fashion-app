import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/banner_slider.dart';
import '../../widgets/flash_sale_timer.dart';
import '../../widgets/product_card.dart';
import '../notification/notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: products.isLoading
            ? _buildShimmer()
            : RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => products.loadHomeData(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Xin chào 👋',
                              style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14)),
                          Text(
                            auth.user?.fullName.split(' ').last ??
                                'Khách',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const NotificationScreen()),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color:
                                Colors.black.withOpacity(0.06),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: const Icon(
                              Icons.notifications_outlined,
                              size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) {
                        products.searchProducts(v);
                        setState(() => _isSearching = v.isNotEmpty);
                      },
                      decoration: InputDecoration(
                        hintText: 'Tìm kiếm sản phẩm...',
                        hintStyle:
                        TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(Icons.search,
                            color: Colors.grey[400]),
                        suffixIcon: _isSearching
                            ? IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            products.searchProducts('');
                            setState(
                                    () => _isSearching = false);
                          },
                        )
                            : IconButton(
                          icon: const Icon(Icons.tune,
                              color: AppColors.primary),
                          onPressed: () {},
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ),
              ),

              if (_isSearching) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                    const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      products.searchResults.isEmpty
                          ? 'Không tìm thấy sản phẩm nào'
                          : 'Tìm thấy ${products.searchResults.length} sản phẩm',
                      style: TextStyle(
                          color: Colors.grey[600], fontSize: 13),
                    ),
                  ),
                ),
                if (products.searchResults.isNotEmpty)
                  SliverPadding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                            (_, i) => ProductCard(
                            product: products.searchResults[i],
                            isGrid: true),
                        childCount: products.searchResults.length,
                      ),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                    ),
                  ),
              ] else ...[
                const SliverToBoxAdapter(child: BannerSlider()),

                if (products.flashSaleProducts.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: '⚡ Flash Sale',
                      trailing: const FlashSaleTimer(
                          durationSeconds: 2 * 60 * 60),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 260,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16),
                        itemCount:
                        products.flashSaleProducts.length,
                        itemBuilder: (_, i) => Padding(
                          padding:
                          const EdgeInsets.only(right: 12),
                          child: ProductCard(
                              product:
                              products.flashSaleProducts[i]),
                        ),
                      ),
                    ),
                  ),
                ],

                if (products.featuredProducts.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: _SectionHeader(
                        title: 'Sản phẩm nổi bật'),
                  ),
                  SliverPadding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                            (_, i) => ProductCard(
                            product: products.featuredProducts[i],
                            isGrid: true),
                        childCount:
                        products.featuredProducts.length,
                      ),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                    ),
                  ),
                ],

                if (products.allProducts.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(
                      title: '🆕 Bộ sưu tập mới',
                      trailing: Text(
                        '${products.allProducts.length} sản phẩm',
                        style: TextStyle(
                            color: Colors.grey[500], fontSize: 13),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                            (_, i) => ProductCard(
                            product: products.allProducts[i],
                            isGrid: true),
                        childCount: products.allProducts.length,
                      ),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                    ),
                  ),
                ],
              ],

              const SliverToBoxAdapter(
                  child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _ShimmerBox(width: 70, height: 14),
                const SizedBox(height: 6),
                _ShimmerBox(width: 110, height: 20),
              ]),
              _ShimmerBox(width: 42, height: 42, radius: 12),
            ],
          ),
          const SizedBox(height: 16),
          _ShimmerBox(width: double.infinity, height: 52, radius: 14),
          const SizedBox(height: 16),
          _ShimmerBox(width: double.infinity, height: 200, radius: 18),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
              children: List.generate(
                4,
                    (_) => _ShimmerBox(
                    width: double.infinity,
                    height: double.infinity,
                    radius: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          trailing ??
              Text('Xem tất cả',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                      fontSize: 13)),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const _ShimmerBox(
      {required this.width, required this.height, this.radius = 8});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween(begin: 0.35, end: 0.8).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.grey[300]!.withOpacity(_anim.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}