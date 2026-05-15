import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../core/constants/app_colors.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _current = 0;

  final List<Map<String, dynamic>> _banners = [
    {
      'imageUrl':
      'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80',
      'tag': 'Mùa hè 2024',
      'title': 'Thời trang\nnữ cao cấp',
      'cta': 'Khám phá',
      'tagColor': const Color(0xFFFF6B9D),
    },
    {
      'imageUrl':
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80',
      'tag': 'Flash Sale',
      'title': 'Giảm đến\n50% hôm nay',
      'cta': 'Mua ngay',
      'tagColor': const Color(0xFFFF4444),
    },
    {
      'imageUrl':
      'https://images.unsplash.com/photo-1469334031218-e382a71b716b?w=800&q=80',
      'tag': 'Hàng mới về',
      'title': 'Bộ sưu tập\nthu đông',
      'cta': 'Xem ngay',
      'tagColor': const Color(0xFF7E57C2),
    },
    {
      'imageUrl':
      'https://images.unsplash.com/photo-1445205170230-053b83016050?w=800&q=80',
      'tag': 'Phong cách',
      'title': 'Thời trang\nnam hiện đại',
      'cta': 'Xem thêm',
      'tagColor': const Color(0xFF4A90D9),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 200,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayCurve: Curves.easeInOut,
            enlargeCenterPage: true,
            enlargeFactor: 0.08,
            viewportFraction: 0.92,
            onPageChanged: (i, _) => setState(() => _current = i),
          ),
          items: _banners.map((b) {
            final tagColor = b['tagColor'] as Color;
            return ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: b['imageUrl'],
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) =>
                        Container(color: Colors.grey[300]),
                  ),

                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Colors.black.withOpacity(0.65),
                          Colors.black.withOpacity(0.08),
                        ],
                      ),
                    ),
                  ),

                  Positioned(
                    right: 16,
                    top: 0,
                    bottom: 0,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: tagColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            b['tag'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          b['title'],
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            b['cta'],
                            style: TextStyle(
                              color: tagColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
                (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _current == i ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _current == i ? AppColors.primary : Colors.grey[300],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}