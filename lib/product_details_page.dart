
import 'package:flutter/material.dart';

import 'demo_data.dart';
import 'product_offers_page.dart';
import 'favorites_service.dart';

class ProductDetailsPage extends StatelessWidget {
  final String language;
  final Map<String, dynamic> product;

  const ProductDetailsPage({
    super.key,
    required this.language,
    required this.product,
  });

  static const navy = Color(0xFF102A43);
  static const gold = Color(0xFFD6A84F);
  static const background = Color(0xFFF5F6F8);

  String tr(String ku, String ar, String en) {
    if (language == 'ar') return ar;
    if (language == 'en') return en;
    return ku;
  }

  static const Map<String, String> categoryImages = {
    'cement': 'assets/categories/cement.jpg',
    'steel': 'assets/categories/steel.jpg',
    'blocks': 'assets/categories/blocks.jpg',
    'sand': 'assets/categories/sand.jpg',
    'tiles': 'assets/categories/tiles.jpg',
    'paint': 'assets/categories/paint.jpg',
    'plumbing': 'assets/categories/plumbing.jpg',
    'electrical': 'assets/categories/electrical.jpg',
    'wood': 'assets/categories/wood.jpg',
    'doors': 'assets/categories/doors.jpg',
    'insulation': 'assets/categories/insulation.jpg',
    'tools': 'assets/categories/tools.jpg',
  };

  @override
  Widget build(BuildContext context) {
    final categoryId = product['category']?.toString() ?? '';
    final image = categoryImages[categoryId];
    final productOffers = offersForProduct(product['id']);
    final unit = unitText(product['unit'], language);

    final category = categories.firstWhere(
      (item) => item['id'] == categoryId,
      orElse: () => <String, dynamic>{},
    );

    final isRtl = language != 'en';

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text(
            tr('وردەکاری بەرهەم', 'تفاصيل المنتج', 'Product Details'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          actions: [
            AnimatedBuilder(
              animation: FavoritesService.instance,
              builder: (context, child) {
                final isFavorite = FavoritesService.instance.isFavorite(
                  product['id'],
                );

                return IconButton(
                  tooltip: isFavorite
                      ? tr('لابردن لە دڵخوازەکان', 'إزالة من المفضلة', 'Remove from favorites')
                      : tr('زیادکردن بۆ دڵخوازەکان', 'إضافة إلى المفضلة', 'Add to favorites'),
                  onPressed: () {
                    FavoritesService.instance.toggle(product['id']);
                  },
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: gold,
                    size: 27,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              height: 270,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: navy.withOpacity(0.07),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null)
                    Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.construction,
                        size: 75,
                        color: navy,
                      ),
                    )
                  else
                    const Icon(
                      Icons.construction,
                      size: 75,
                      color: navy,
                    ),
                  Positioned(
                    top: 15,
                    right: 15,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: navy.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        tr('کەرەستەی بیناسازی', 'مواد البناء', 'Building Material'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Text(
              pickName(product, language),
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w800,
                color: navy,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              tr(
                'وردەکاری و زانیارییەکانی ئەم بەرهەمە',
                'معلومات وتفاصيل هذا المنتج',
                'Product information and specifications',
              ),
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: navy.withOpacity(0.045),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  if (category.isNotEmpty) ...[
                    _infoRow(
                      Icons.category_outlined,
                      tr('جۆر', 'الفئة', 'Category'),
                      pickName(category, language),
                    ),
                    const Divider(height: 28),
                  ],
                  _infoRow(
                    Icons.straighten_rounded,
                    tr('یەکەی پێوانە', 'وحدة القياس', 'Measurement Unit'),
                    unit,
                  ),
                  const Divider(height: 28),
                  _infoRow(
                    Icons.storefront_outlined,
                    tr('کۆمپانیاکان', 'الشركات', 'Suppliers'),
                    '${productOffers.length}',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF102A43),
                    Color(0xFF193D5B),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: navy.withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    height: 58,
                    width: 58,
                    decoration: BoxDecoration(
                      color: gold.withOpacity(0.17),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_offer_rounded,
                      color: gold,
                      size: 29,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    tr(
                      'نرخەکان بەراورد بکە',
                      'قارن الأسعار',
                      'Compare Prices',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    tr(
                      '${productOffers.length} ئۆفەر بەردەستە',
                      '${productOffers.length} عروض متاحة',
                      '${productOffers.length} offers available',
                    ),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: navy,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductOffersPage(
                              language: language,
                              product: product,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tr(
                              'بینینی نرخ و ئۆفەرەکان',
                              'عرض الأسعار والعروض',
                              'View Prices & Offers',
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 9),
                          const Icon(Icons.arrow_forward_rounded),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: gold.withOpacity(0.13),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: gold,
            size: 22,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 14,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
