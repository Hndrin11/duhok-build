
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'demo_data.dart';
import 'product_offers_page.dart';
import 'product_details_page.dart';
import 'supabase_config.dart';
import 'supplier_login_page.dart';
import 'admin_login_page.dart';
import 'public_company_profile_page.dart';

const navy = Color(0xFF102A43);
const gold = Color(0xFFD6A84F);
const backgroundColor = Color(0xFFF5F6F8);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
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
  String selectedCategory = 'all';
  String searchText = '';

  String selectedArea = 'all';
  double? minPrice;
  double? maxPrice;

  bool isFilterOpen = false;

  // Advertisement state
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

  // Advertisement banner: 15% screen height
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
        color: Colors.white,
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
                  // Close button on the left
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
                      color: Colors.grey,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: 5),

                  // Advertisement image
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
                            color: backgroundColor,
                            child: const Icon(
                              Icons.campaign,
                              color: navy,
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
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.campaign,
                        color: navy,
                        size: 28,
                      ),
                    ),

                  const SizedBox(width: 12),

                  // Advertisement information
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
                            color: navy,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 5),

                        // Clearly mark this as an advertisement
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3D9),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            'ADVERTISEMENT',
                            style: TextStyle(
                              color: Color(0xFF9A6A16),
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
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey.shade600,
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
        duration: const Duration(milliseconds: 200),
        width: 145,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? gold : Colors.grey.shade200,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 100,
              width: double.infinity,
              child: image == null
                  ? const Icon(Icons.construction, size: 40)
                  : Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey,
                          size: 35,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 11,
              ),
              child: Text(
                pickName(category, language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? navy : Colors.black87,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget productCard(Map<String, dynamic> product) {
    final productOffers = offersForProduct(product['id'].toString());

    final cheapest =
        productOffers.isNotEmpty ? productOffers.first['price'] : null;

    final categoryId = normalizeCategoryId(product['category']);
    final image = categoryImages[categoryId];
    final unit = unitText(product['unit']?.toString() ?? 'piece', language);

    return InkWell(
      borderRadius: BorderRadius.circular(17),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 9,
              offset: const Offset(0, 3),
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
                        color: const Color(0xFFE8EEF4),
                        child: const Icon(
                          Icons.construction,
                          color: navy,
                          size: 45,
                        ),
                      ),
                    )
                  else
                    Container(
                      color: const Color(0xFFE8EEF4),
                      child: const Icon(
                        Icons.construction,
                        color: navy,
                        size: 45,
                      ),
                    ),
                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: navy.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${productOffers.length} ${tr('کۆمپانیا', 'شركات', 'companies')}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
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
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 7),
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
                        color: Color(0xFF16865B),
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
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        tr('بینینی ئۆفەرەکان', 'عرض العروض', 'View offers'),
                        style: const TextStyle(
                          color: navy,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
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
  }

  Widget buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102A43), Color(0xFF244D70)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.18),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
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
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 17),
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
          const SizedBox(height: 10),
          Text(
            tr(
              'بەراوردی نرخ و دۆزینەوەی باشترین کۆمپانیاکان لە دهۆک',
              'قارن الأسعار واكتشف أفضل الشركات في دهوك',
              'Compare prices and discover suppliers in Duhok',
            ),
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(Icons.verified, color: gold, size: 19),
              const SizedBox(width: 7),
              Text(
                tr(
                  'بەراوردی ئۆفەرەکان بە ئاسانی',
                  'قارن العروض بسهولة',
                  'Compare offers easily',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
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
        prefixIcon: const Icon(Icons.search, color: navy),
        suffixIcon: searchText.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () {
                  setState(() {
                    searchText = '';
                  });
                },
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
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
                  color: navy,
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
                    color: Color(0xFFB17A25),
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
                icon: const Icon(Icons.close, color: navy),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tr('ناوچە', 'المنطقة', 'Area'),
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedArea,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: navy,
              ),
              filled: true,
              fillColor: backgroundColor,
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
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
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
                    prefixText: '\$ ',
                    filled: true,
                    fillColor: backgroundColor,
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
                    prefixText: '\$ ',
                    filled: true,
                    fillColor: backgroundColor,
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
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Small floating filter button on the right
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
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
                      color: navy,
                      size: 25,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = language != 'en';
    final visibleProducts = filteredProducts;

    final hasFilters = selectedCategory != 'all' ||
        selectedArea != 'all' ||
        minPrice != null ||
        maxPrice != null ||
        searchText.isNotEmpty;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.home_work_rounded,
                  color: navy,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Duhok Build',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ],
          ),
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
        body: SafeArea(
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
                                      ? navy
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                    color: selectedCategory == 'all'
                                        ? navy
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.grid_view_rounded,
                                      color: selectedCategory == 'all'
                                          ? gold
                                          : navy,
                                      size: 34,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      tr('هەموویان', 'الكل', 'All'),
                                      style: TextStyle(
                                        color: selectedCategory == 'all'
                                            ? Colors.white
                                            : navy,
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
                              color: navy,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      if (visibleProducts.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search_off,
                                color: Colors.grey,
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
                                  color: navy,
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
                          color: navy,
                          borderRadius: BorderRadius.circular(18),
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
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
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
        ),

        // Advertisement banner at the bottom of Home Page
        bottomNavigationBar: buildAdvertisementBanner(),
      ),
    );
  }
}
