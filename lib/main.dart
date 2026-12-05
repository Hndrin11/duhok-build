import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'demo_data.dart';
import 'product_offers_page.dart';
import 'product_details_page.dart';
import 'supabase_config.dart';
import 'supplier_login_page.dart';
import 'admin_login_page.dart';
import 'public_company_profile_page.dart';
import 'widgets/brand_logo.dart';
import 'rental_page.dart';
import 'rental_provider_register_page.dart';
import 'favorites_page.dart';
import 'favorites_service.dart';

// ============================================================
// DUHOK BUILD - PREMIUM DARK THEME
// ============================================================

const navy = Color(0xFF171717);
const gold = Color(0xFFD6A84F);
const backgroundColor = Color(0xFF171717);
const cardColor = Color(0xFF202020);
const inputColor = Color(0xFF292929);
const secondaryTextColor = Color(0xFFBDBDBD);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
  );

  try {
    await loadDataFromSupabase();
    debugPrint(
      'SUPABASE OK: ${productsList.length} products, ${offers.length} offers loaded',
    );
  } catch (e) {
    debugPrint('SUPABASE ERROR (using demo data): $e');
  }

  // Initialize Favorites and load saved products.
  await FavoritesService.instance.init();

  runApp(const DuhokBuildApp());
}

class DuhokBuildApp extends StatelessWidget {
  const DuhokBuildApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Duhok Build',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: gold,
          surface: cardColor,
          onPrimary: navy,
          onSecondary: navy,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
        fontFamily: 'Arial',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String language = 'ku';
  int currentIndex = 0;

  String selectedCategory = 'all';
  String searchText = '';

  String selectedArea = 'all';
  double? minPrice;
  double? maxPrice;

  bool isFilterOpen = false;

  Map<String, dynamic>? advertisement;
  bool showAdvertisement = false;
  Timer? advertisementTimer;

  @override
  void initState() {
    super.initState();
    loadAdvertisement();
  }

  @override
  void dispose() {
    advertisementTimer?.cancel();
    super.dispose();
  }

  Future<void> loadAdvertisement() async {
    try {
      final data = await Supabase.instance.client
          .from('advertisements')
          .select('id, company_id, title, message, image_url')
          .eq('status', 'approved')
          .eq('is_active', true)
          .order('published_at', ascending: false)
          .limit(1);

      if (!mounted || data.isEmpty) return;

      setState(() {
        advertisement = Map<String, dynamic>.from(data.first);
        showAdvertisement = true;
      });

      advertisementTimer?.cancel();

      advertisementTimer = Timer(
        const Duration(seconds: 15),
        () {
          if (mounted) {
            setState(() {
              showAdvertisement = false;
            });
          }
        },
      );
    } catch (error) {
      debugPrint('ADVERTISEMENT ERROR: $error');
    }
  }

  void openAdvertisement() {
    if (advertisement == null) return;

    final companyId =
        advertisement!['company_id']?.toString() ?? '';

    if (companyId.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PublicCompanyProfilePage(
          companyId: companyId,
          language: language,
        ),
      ),
    );
  }

  Widget buildAdvertisementBanner() {
    if (!showAdvertisement || advertisement == null) {
      return const SizedBox.shrink();
    }

    final title = advertisement!['title']?.toString() ?? '';
    final message = advertisement!['message']?.toString() ?? '';
    final imageUrl = advertisement!['image_url']?.toString() ?? '';

    final bannerHeight = MediaQuery.of(context).size.height * 0.15;
    final imageSize = bannerHeight * 0.65;

    return SafeArea(
      top: false,
      child: Material(
        color: cardColor,
        elevation: 8,
        child: SizedBox(
          height: bannerHeight,
          child: InkWell(
            onTap: openAdvertisement,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close advertisement',
                    onPressed: () {
                      setState(() {
                        showAdvertisement = false;
                      });
                      advertisementTimer?.cancel();
                    },
                    icon: const Icon(
                      Icons.close,
                      color: secondaryTextColor,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 5),
                  if (imageUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(
                        imageUrl,
                        width: imageSize,
                        height: imageSize,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            width: imageSize,
                            height: imageSize,
                            color: inputColor,
                            child: const Icon(
                              Icons.campaign,
                              color: gold,
                            ),
                          );
                        },
                      ),
                    )
                  else
                    Container(
                      width: imageSize,
                      height: imageSize,
                      decoration: BoxDecoration(
                        color: inputColor,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.campaign,
                        color: gold,
                        size: 28,
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: gold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: gold.withOpacity(0.35),
                            ),
                          ),
                          child: const Text(
                            'ADVERTISEMENT',
                            style: TextStyle(
                              color: gold,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: gold,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String tr(String ku, String ar, String en) {
    if (language == 'ar') return ar;
    if (language == 'en') return en;
    return ku;
  }

  final Map<String, String> categoryImages = {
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

  List<String> get availableAreas {
    final areaSet = <String>{};

    for (final company in companies) {
      final area = company['area']?.toString().trim() ?? '';
      if (area.isNotEmpty) {
        areaSet.add(area);
      }
    }

    final result = areaSet.toList()..sort();
    return result;
  }

  List<Map<String, dynamic>> get filteredProducts {
    return productsList.where((product) {
      final category = normalizeCategoryId(product['category']);

      final matchesCategory = selectedCategory == 'all' ||
          category == normalizeCategoryId(selectedCategory);

      final productNames = [
        product['ku'],
        product['ar'],
        product['en'],
      ].map((value) => value?.toString().toLowerCase() ?? '');

      final productOffers = offersForProduct(
        product['id'].toString(),
      );

      final companyNames = productOffers.map((offer) {
        final company = offer['company'] as Map<String, dynamic>;
        return company['name']?.toString().toLowerCase() ?? '';
      });

      final companyAreas = productOffers.map((offer) {
        final company = offer['company'] as Map<String, dynamic>;
        return company['area']?.toString().toLowerCase() ?? '';
      });

      final query = searchText.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          productNames.any((name) => name.contains(query)) ||
          companyNames.any((name) => name.contains(query)) ||
          companyAreas.any((area) => area.contains(query));

      final matchesArea = selectedArea == 'all' ||
          companyAreas.any(
            (area) => area == selectedArea.toLowerCase(),
          );

      final matchingPrices = productOffers.where((offer) {
        final price = (offer['price'] as num).toDouble();

        return (minPrice == null || price >= minPrice!) &&
            (maxPrice == null || price <= maxPrice!);
      }).toList();

      final matchesPrice =
          (minPrice == null && maxPrice == null) ||
              matchingPrices.isNotEmpty;

      return matchesCategory &&
          matchesSearch &&
          matchesArea &&
          matchesPrice;
    }).toList();
  }

  void openAdminPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminLoginPage(),
      ),
    );
  }

  void openSupplierPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SupplierLoginPage(language: language),
      ),
    );
  }

  void selectCategory(String category) {
    setState(() {
      selectedCategory = category;
    });
  }

  void clearFilters() {
    setState(() {
      selectedCategory = 'all';
      selectedArea = 'all';
      minPrice = null;
      maxPrice = null;
      searchText = '';
    });
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: secondaryTextColor,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget categoryCard(Map<String, dynamic> category) {
    final id = category['id'].toString();
    final selected = selectedCategory == id;
    final image = categoryImages[normalizeCategoryId(id)];

    return GestureDetector(
      onTap: () => selectCategory(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 150,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? gold
                : Colors.white.withOpacity(0.10),
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? gold.withOpacity(0.13)
                  : Colors.black.withOpacity(0.25),
              blurRadius: selected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 105,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null)
                    Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.construction,
                          color: gold,
                          size: 38,
                        ),
                      ),
                    )
                  else
                    const Center(
                      child: Icon(
                        Icons.construction,
                        color: gold,
                        size: 38,
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 35,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.65),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (selected)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                        Icons.check_circle,
                        color: gold,
                        size: 21,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 12,
              ),
              child: Text(
                pickName(category, language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? gold : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PRODUCT CARD WITH FAVORITES
  // ============================================================

  Widget productCard(Map<String, dynamic> product) {
    final productOffers = offersForProduct(product['id'].toString());

    final cheapest =
        productOffers.isNotEmpty ? productOffers.first['price'] : null;

    final categoryId = normalizeCategoryId(product['category']);
    final image = categoryImages[categoryId];
    final unit = unitText(
      product['unit']?.toString() ?? 'piece',
      language,
    );

    return AnimatedBuilder(
      animation: FavoritesService.instance,
      builder: (context, child) {
        final isFavorite =
            FavoritesService.instance.isFavorite(product['id']);

        return InkWell(
          borderRadius: BorderRadius.circular(18),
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
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: gold.withOpacity(0.22),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (image != null)
                        Image.asset(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: inputColor,
                            child: const Icon(
                              Icons.construction,
                              color: gold,
                              size: 45,
                            ),
                          ),
                        )
                      else
                        Container(
                          color: inputColor,
                          child: const Icon(
                            Icons.construction,
                            color: gold,
                            size: 45,
                          ),
                        ),

                      // Favorite button.
                      Positioned(
                        top: 9,
                        left: 9,
                        child: Material(
                          color: navy.withOpacity(0.94),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              FavoritesService.instance.toggle(
                                product['id'],
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite ? gold : Colors.white,
                                size: 21,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Number of companies.
                      Positioned(
                        top: 9,
                        right: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: navy.withOpacity(0.94),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: gold.withOpacity(0.55),
                            ),
                          ),
                          child: Text(
                            '${productOffers.length} ${tr('کۆمپانیا', 'شركات', 'companies')}',
                            style: const TextStyle(
                              color: gold,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 38,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.55),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pickName(product, language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 9),
                      if (cheapest != null)
                        Text(
                          tr(
                            'لە $cheapest \$ $unit',
                            'من $cheapest \$ $unit',
                            'From $cheapest \$ $unit',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        )
                      else
                        Text(
                          tr(
                            'نرخ بەردەست نییە',
                            'السعر غير متوفر',
                            'Price not available',
                          ),
                          style: const TextStyle(
                            color: secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),
                      const SizedBox(height: 11),
                      Divider(
                        color: Colors.white.withOpacity(0.12),
                        height: 1,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr(
                                'بینینی ئۆفەرەکان',
                                'عرض العروض',
                                'View offers',
                              ),
                              style: const TextStyle(
                                color: gold,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                            color: gold,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: gold.withOpacity(0.45),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.30),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.13),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: gold.withOpacity(0.5),
              ),
            ),
            child: Text(
              tr(
                'بازاڕی کەرەستەی بیناسازی',
                'سوق مواد البناء',
                'CONSTRUCTION MARKETPLACE',
              ),
              style: const TextStyle(
                color: gold,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tr(
              'هەموو پێویستییەکانی بیناسازی لە یەک شوێن',
              'كل احتياجات البناء في مكان واحد',
              'Everything for your building, in one place',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'بەراوردی نرخ و دۆزینەوەی باشترین کۆمپانیاکان لە دهۆک',
              'قارن الأسعار واكتشف أفضل الشركات في دهوك',
              'Compare prices and discover suppliers in Duhok',
            ),
            style: const TextStyle(
              color: secondaryTextColor,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(
                Icons.verified,
                color: gold,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(
                    'بەراوردی ئۆفەرەکان بە ئاسانی',
                    'قارن العروض بسهولة',
                    'Compare offers easily',
                  ),
                  style: const TextStyle(
                    color: gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSearch() {
    return TextField(
      style: const TextStyle(color: Colors.white),
      cursorColor: gold,
      onChanged: (value) {
        setState(() {
          searchText = value;
        });
      },
      decoration: InputDecoration(
        hintText: tr(
          'گەڕان بە ناوی کەرەستە یان کۆمپانیا...',
          'ابحث عن مادة أو شركة...',
          'Search products or companies...',
        ),
        hintStyle: const TextStyle(color: secondaryTextColor),
        prefixIcon: const Icon(Icons.search, color: gold),
        suffixIcon: searchText.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close, color: secondaryTextColor),
                onPressed: () {
                  setState(() {
                    searchText = '';
                  });
                },
              ),
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.10),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.10),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
      ),
    );
  }

  Widget buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: gold.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune, color: gold, size: 21),
              const SizedBox(width: 8),
              Text(
                tr('فلتەرەکان', 'الفلاتر', 'Filters'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: clearFilters,
                child: Text(
                  tr('پاککردنەوە', 'مسح الفلاتر', 'Clear all'),
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close filters',
                onPressed: () {
                  setState(() {
                    isFilterOpen = false;
                  });
                },
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tr('ناوچە', 'المنطقة', 'Area'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedArea,
            isExpanded: true,
            dropdownColor: cardColor,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: gold,
              ),
              filled: true,
              fillColor: inputColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: [
              DropdownMenuItem(
                value: 'all',
                child: Text(
                  tr('هەموو ناوچەکان', 'كل المناطق', 'All areas'),
                ),
              ),
              ...availableAreas.map(
                (area) => DropdownMenuItem(
                  value: area,
                  child: Text(area),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() {
                selectedArea = value ?? 'all';
              });
            },
          ),
          const SizedBox(height: 16),
          Text(
            tr('مەودای نرخ', 'نطاق السعر', 'Price range'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  cursorColor: gold,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      minPrice = value.trim().isEmpty
                          ? null
                          : double.tryParse(value);
                    });
                  },
                  decoration: InputDecoration(
                    hintText: tr('لە نرخ', 'من السعر', 'Min price'),
                    hintStyle: const TextStyle(
                      color: secondaryTextColor,
                    ),
                    prefixText: '\$ ',
                    prefixStyle: const TextStyle(color: gold),
                    filled: true,
                    fillColor: inputColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  cursorColor: gold,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      maxPrice = value.trim().isEmpty
                          ? null
                          : double.tryParse(value);
                    });
                  },
                  decoration: InputDecoration(
                    hintText: tr('تا نرخ', 'إلى السعر', 'Max price'),
                    hintStyle: const TextStyle(
                      color: secondaryTextColor,
                    ),
                    prefixText: '\$ ',
                    prefixStyle: const TextStyle(color: gold),
                    filled: true,
                    fillColor: inputColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (minPrice != null &&
              maxPrice != null &&
              minPrice! > maxPrice!) ...[
            const SizedBox(height: 8),
            Text(
              tr(
                'کەمترین نرخ نابێت لە زۆرترین نرخ گەورەتر بێت',
                'الحد الأدنى لا يمكن أن يكون أكبر من الحد الأعلى',
                'Minimum price cannot exceed maximum price',
              ),
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildFloatingFilter() {
    final screenWidth = MediaQuery.of(context).size.width;
    final panelWidth = screenWidth < 360 ? screenWidth - 32 : 310.0;

    return Positioned(
      right: 12,
      top: 150,
      child: Material(
        color: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: isFilterOpen ? panelWidth : 48,
          height: isFilterOpen ? 430 : 48,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: gold.withOpacity(0.30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: isFilterOpen
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: buildFilters(),
                )
              : InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      isFilterOpen = true;
                    });
                  },
                  child: const Center(
                    child: Icon(
                      Icons.tune,
                      color: gold,
                      size: 25,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget buildHomeBody() {
    final visibleProducts = filteredProducts;

    final hasFilters = selectedCategory != 'all' ||
        selectedArea != 'all' ||
        minPrice != null ||
        maxPrice != null ||
        searchText.isNotEmpty;

    return SafeArea(
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 1000
                  ? 4
                  : width >= 650
                      ? 3
                      : 2;

              return ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: width > 900 ? 35 : 16,
                  vertical: 18,
                ),
                children: [
                  buildHero(),
                  const SizedBox(height: 20),
                  buildSearch(),
                  const SizedBox(height: 25),
                  sectionTitle(
                    tr('بەشەکان', 'الأقسام', 'Categories'),
                    subtitle: tr(
                      'جۆری کەرەستەی پێویست هەڵبژێرە',
                      'اختر نوع مواد البناء',
                      'Choose a material category',
                    ),
                  ),
                  SizedBox(
                    height: 155,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        GestureDetector(
                          onTap: () => selectCategory('all'),
                          child: Container(
                            width: 105,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: selectedCategory == 'all'
                                  ? const Color(0xFF302718)
                                  : cardColor,
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: selectedCategory == 'all'
                                    ? gold
                                    : Colors.white.withOpacity(0.10),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.grid_view_rounded,
                                  color: gold,
                                  size: 34,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  tr('هەموویان', 'الكل', 'All'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        ...categories.map(categoryCard),
                      ],
                    ),
                  ),
                  const SizedBox(height: 27),
                  sectionTitle(
                    tr(
                      'کەرەستەکان',
                      'مواد البناء',
                      'Construction Materials',
                    ),
                    subtitle: tr(
                      'کلیک لەسەر کەرەستەکە بکە بۆ بینینی ئۆفەرەکان',
                      'اضغط على المادة لرؤية العروض',
                      'Select a material to compare supplier offers',
                    ),
                  ),
                  if (hasFilters)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        tr(
                          '${visibleProducts.length} کەرەستە دۆزرایەوە',
                          'تم العثور على ${visibleProducts.length} مواد',
                          '${visibleProducts.length} products found',
                        ),
                        style: const TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  if (visibleProducts.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: gold.withOpacity(0.20),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off,
                            color: gold,
                            size: 45,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tr(
                              'هیچ کەرەستەیەک نەدۆزرایەوە',
                              'لم يتم العثور على مواد',
                              'No products found',
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: clearFilters,
                            child: Text(
                              tr(
                                'پاککردنەوەی فلتەرەکان',
                                'مسح الفلاتر',
                                'Clear filters',
                              ),
                              style: const TextStyle(color: gold),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visibleProducts.length,
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 255,
                      ),
                      itemBuilder: (context, index) {
                        return productCard(visibleProducts[index]);
                      },
                    ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: gold.withOpacity(0.30),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.home_work_rounded,
                          color: gold,
                          size: 30,
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Duhok Build',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tr(
                            'پلاتفۆرمی کەرەستەی بیناسازی لە دهۆک',
                            'منصة مواد البناء في دهوك',
                            'Construction marketplace in Duhok',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Duhok Build © 2026',
                          style: TextStyle(
                            color: gold.withOpacity(0.9),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          buildFloatingFilter(),
        ],
      ),
    );
  }

  // ============================================================
  // NAVIGATION - RENTAL PAGE LANGUAGE
  // ============================================================

  void onNavigationSelected(int index) {
    if (index == 1) {
      setState(() {
        currentIndex = 1;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RentalPage(
            language: language,
            onLanguageChanged: (newLanguage) {
              setState(() {
                language = newLanguage;
              });
            },
          ),
        ),
      ).then((_) {
        if (!mounted) return;

        setState(() {
          currentIndex = 0;
        });
      });

      return;
    }

    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = language != 'en';

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          titleSpacing: 16,
          title: BrandLogo(height: 48),
          actions: [
            IconButton(
              tooltip: 'Admin',
              icon: const Icon(Icons.admin_panel_settings_outlined),
              onPressed: openAdminPage,
            ),
            IconButton(
              tooltip: tr('دابینکەر', 'المورد', 'Supplier'),
              icon: const Icon(Icons.storefront_outlined),
              onPressed: openSupplierPage,
            ),
            PopupMenuButton<String>(
              initialValue: language,
              tooltip: 'Language',
              icon: const Icon(Icons.language),
              color: cardColor,
              onSelected: (value) {
                setState(() {
                  language = value;
                });
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'ku', child: Text('کوردی')),
                PopupMenuItem(value: 'ar', child: Text('العربية')),
                PopupMenuItem(value: 'en', child: Text('English')),
              ],
            ),
            const SizedBox(width: 5),
          ],
        ),
        body: currentIndex == 2
            ? FavoritesPage(language: language)
            : buildHomeBody(),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildAdvertisementBanner(),
            NavigationBar(
              backgroundColor: navy,
              indicatorColor: gold.withOpacity(0.18),
              selectedIndex: currentIndex,
              onDestinationSelected: onNavigationSelected,

              // Bottom navigation labels change with app language.
              destinations: [
                NavigationDestination(
                  icon: const Icon(
                    Icons.home_outlined,
                    color: Colors.white70,
                  ),
                  selectedIcon: const Icon(
                    Icons.home,
                    color: gold,
                  ),
                  label: tr('سەرەکی', 'الرئيسية', 'Home'),
                ),
                NavigationDestination(
                  icon: const Icon(
                    Icons.construction_outlined,
                    color: Colors.white70,
                  ),
                  selectedIcon: const Icon(
                    Icons.construction,
                    color: gold,
                  ),
                  label: tr(
                    'کرێدانی ئامێر',
                    'تأجير المعدات',
                    'Rental',
                  ),
                ),
                NavigationDestination(
                  icon: const Icon(
                    Icons.favorite_border,
                    color: Colors.white70,
                  ),
                  selectedIcon: const Icon(
                    Icons.favorite,
                    color: gold,
                  ),
                  label: tr(
                    'دڵخوازەکان',
                    'المفضلة',
                    'Favorites',
                  ),
                ),
                NavigationDestination(
                  icon: const Icon(
                    Icons.person_outline,
                    color: Colors.white70,
                  ),
                  selectedIcon: const Icon(
                    Icons.person,
                    color: gold,
                  ),
                  label: tr(
                    'پرۆفایل',
                    'الملف الشخصي',
                    'Profile',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}