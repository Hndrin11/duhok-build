
import 'package:flutter/material.dart';

import 'demo_data.dart';
import 'favorites_service.dart';
import 'product_details_page.dart';

class FavoritesPage extends StatelessWidget {
  final String language;

  const FavoritesPage({
    super.key,
    this.language = 'ku',
  });

  String tr(String ku, String ar, String en) {
    if (language == 'ar') return ar;
    if (language == 'en') return en;
    return ku;
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD6A84F);
    const background = Color(0xFF171717);
    const card = Color(0xFF202020);

    return Directionality(
      textDirection:
          language == 'en' ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          elevation: 0,
          title: Text(
            tr('دڵخوازەکان', 'المفضلة', 'Favorites'),
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: AnimatedBuilder(
          animation: FavoritesService.instance,
          builder: (context, child) {
            final favoriteIds =
                FavoritesService.instance.favoriteIds;

            final favoriteProducts = productsList.where((product) {
              final id = product['id'];
              return id != null &&
                  favoriteIds.contains(id.toString());
            }).toList();

            if (favoriteProducts.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: gold.withOpacity(0.25),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_border_rounded,
                          size: 75,
                          color: gold,
                        ),
                        const SizedBox(height: 22),
                        Text(
                          tr(
                            'هێشتا هیچ بەرهەمێکت زیاد نەکردووە',
                            'لم تقم بإضافة أي منتجات بعد',
                            'No favorite products yet',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tr(
                            'بەرهەمە دڵخوازەکانت زیاد بکە بۆ ئەوەی لێرە بیانبینیت.',
                            'أضف منتجاتك المفضلة لتظهر هنا.',
                            'Add products to your favorites and they will appear here.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFBDBDBD),
                            fontSize: 14,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favoriteProducts.length,
              itemBuilder: (context, index) {
                final product = favoriteProducts[index];

                return Card(
                  color: card,
                  margin: const EdgeInsets.only(bottom: 13),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                    side: BorderSide(
                      color: gold.withOpacity(0.18),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                    title: Text(
                      pickName(product, language),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF303030),
                      child: Icon(
                        Icons.construction_rounded,
                        color: gold,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: tr(
                        'لابردن لە دڵخوازەکان',
                        'إزالة من المفضلة',
                        'Remove from favorites',
                      ),
                      onPressed: () {
                        FavoritesService.instance.remove(
                          product['id'],
                        );
                      },
                      icon: const Icon(
                        Icons.favorite,
                        color: gold,
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailsPage(
                            language: language,
                            product: product,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
