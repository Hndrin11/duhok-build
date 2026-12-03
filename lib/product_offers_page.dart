
import 'package:flutter/material.dart';
import 'demo_data.dart';
import 'order_form_page.dart';
import 'public_company_profile_page.dart';

class ProductOffersPage extends StatelessWidget {
  final String language;
  final Map<String, dynamic> product;

  const ProductOffersPage({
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

  Widget companyImage(
    String? url, {
    double height = 130,
    double width = double.infinity,
  }) {
    if (url == null || url.trim().isEmpty) {
      return Container(
        height: height,
        width: width,
        color: const Color(0xFFE8EEF4),
        child: const Icon(
          Icons.business,
          size: 45,
          color: navy,
        ),
      );
    }

    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: const Color(0xFFE8EEF4),
          child: const Icon(
            Icons.business,
            size: 45,
            color: navy,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final offersList = offersForProduct(product['id'].toString());

    // Find the lowest offer price.
    final prices = offersList
        .map((offer) => double.tryParse(
              offer['price'].toString(),
            ))
        .whereType<double>()
        .toList();

    final lowestPrice = prices.isEmpty
        ? null
        : prices.reduce((a, b) => a < b ? a : b);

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
            tr('ئۆفەر و نرخەکان', 'العروض والأسعار', 'Offers & Prices'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
        ),
        body: offersList.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 65,
                      color: Colors.blueGrey,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      tr(
                        'هیچ ئۆفەرێک بۆ ئەم بەرهەمە نییە',
                        'لا توجد عروض لهذا المنتج',
                        'No offers available for this product',
                      ),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Product heading
                  Text(
                    pickName(product, language),
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: navy,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    tr(
                      '${offersList.length} ئۆفەر بۆ ئەم بەرهەمە',
                      '${offersList.length} عروض لهذا المنتج',
                      '${offersList.length} supplier offers',
                    ),
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Lowest price summary
                  if (lowestPrice != null)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF102A43),
                            Color(0xFF193D5B),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: gold.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.trending_down,
                              color: gold,
                              size: 27,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(
                                    'کەمترین نرخ',
                                    'أقل سعر',
                                    'Lowest Price',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${lowestPrice.toStringAsFixed(2)} \$',
                                  style: const TextStyle(
                                    color: gold,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.verified,
                            color: gold,
                            size: 27,
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Offer cards
                  ...offersList.map((offer) {
                    final company =
                        offer['company'] as Map<String, dynamic>;

                    final companyId =
                        company['id']?.toString() ?? '';

                    final logoUrl =
                        company['logo_url']?.toString() ?? '';

                    final coverUrl =
                        company['cover_url']?.toString() ?? '';

                    final gallery =
                        (company['gallery'] as List?) ?? [];

                    String mainImage = coverUrl;

                    if (mainImage.isEmpty && gallery.isNotEmpty) {
                      mainImage = gallery.first.toString();
                    }

                    final price = double.tryParse(
                      offer['price'].toString(),
                    );

                    final isBestPrice = price != null &&
                        lowestPrice != null &&
                        price == lowestPrice;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: navy.withOpacity(0.07),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Company cover
                          Stack(
                            children: [
                              SizedBox(
                                height: 175,
                                width: double.infinity,
                                child: companyImage(
                                  mainImage,
                                  height: 175,
                                ),
                              ),

                              Positioned(
                                bottom: 12,
                                left: 14,
                                child: Container(
                                  height: 68,
                                  width: 68,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: companyImage(
                                      logoUrl,
                                      height: 62,
                                      width: 62,
                                    ),
                                  ),
                                ),
                              ),

                              if (isBestPrice)
                                Positioned(
                                  top: 13,
                                  right: 13,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: gold,
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          size: 15,
                                          color: navy,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          tr(
                                            'باشترین نرخ',
                                            'أفضل سعر',
                                            'Best Price',
                                          ),
                                          style: const TextStyle(
                                            color: navy,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          Padding(
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  company['name']?.toString() ?? 'Company',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: navy,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 19,
                                      color: gold,
                                    ),
                                    const SizedBox(width: 7),
                                    Expanded(
                                      child: Text(
                                        '${tr('ناوچە', 'المنطقة', 'Area')}: ${company['area'] ?? '-'}',
                                        style: const TextStyle(
                                          color: Colors.blueGrey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 17),

                                // Price section
                                Container(
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F6F8),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFE5EAF0),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              tr(
                                                'نرخی بەرهەم',
                                                'سعر المنتج',
                                                'Product Price',
                                              ),
                                              style: const TextStyle(
                                                color: Colors.blueGrey,
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              '${offer['price']} \$',
                                              style: const TextStyle(
                                                color: navy,
                                                fontSize: 25,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.payments_outlined,
                                        color: gold,
                                        size: 30,
                                      ),
                                    ],
                                  ),
                                ),

                                // Gallery
                                if (gallery.isNotEmpty) ...[
                                  const SizedBox(height: 17),
                                  Text(
                                    tr(
                                      'وێنەکانی کۆمپانیا',
                                      'صور الشركة',
                                      'Company Gallery',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: navy,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 75,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: gallery.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 9,
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: companyImage(
                                              gallery[index].toString(),
                                              height: 75,
                                              width: 90,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 18),

                                // Company profile button
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    icon: const Icon(
                                      Icons.storefront_outlined,
                                    ),
                                    label: Text(
                                      tr(
                                        'پرۆفایلی کۆمپانیا',
                                        'ملف الشركة',
                                        'Company Profile',
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: navy,
                                      side: const BorderSide(
                                        color: navy,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(13),
                                      ),
                                    ),
                                    onPressed: companyId.isEmpty
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    PublicCompanyProfilePage(
                                                  companyId: companyId,
                                                  language: language,
                                                ),
                                              ),
                                            );
                                          },
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Order button
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton.icon(
                                    icon: const Icon(
                                      Icons.shopping_cart_outlined,
                                    ),
                                    label: Text(
                                      tr(
                                        'داواکردنی بەرهەم',
                                        'اطلب المنتج',
                                        'Order Now',
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: navy,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(13),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              OrderFormPage(
                                            language: language,
                                            product: product,
                                            offer: offer,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
