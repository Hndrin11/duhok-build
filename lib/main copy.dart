
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'demo_data.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
  );

  try {
    await loadDataFromSupabase();
    debugPrint('Categories loaded: ${categories.length}');
    debugPrint('Products loaded: ${productsList.length}');
  } catch (e) {
    debugPrint('Loading error: $e');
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF142C40),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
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
  String search = '';
  String selectedCategory = 'all';

  String t(String ku, String ar, String en) {
    if (language == 'ar') return ar;
    if (language == 'en') return en;
    return ku;
  }

  String categoryOf(Map<String, dynamic> product) {
    return (product['category'] ??
            product['category_id'] ??
            '')
        .toString();
  }

  List<Map<String, dynamic>> get visibleProducts {
    return productsList.where((product) {
      final categoryMatches =
          selectedCategory == 'all' ||
          categoryOf(product) == selectedCategory;

      final name = pickName(product, language).toLowerCase();
      final searchMatches =
          name.contains(search.toLowerCase());

      return categoryMatches && searchMatches;
    }).toList();
  }

  String priceOf(Map<String, dynamic> product) {
    final productOffers =
        offersForProduct(product['id']);

    if (productOffers.isEmpty) {
      return t(
        'نرخ دیاری نەکراوە',
        'السعر غير محدد',
        'Price not available',
      );
    }

    final prices = productOffers
        .map((offer) =>
            double.tryParse(offer['price'].toString()))
        .whereType<double>()
        .toList();

    if (prices.isEmpty) {
      return t(
        'نرخ دیاری نەکراوە',
        'السعر غير محدد',
        'Price not available',
      );
    }

    prices.sort();

    return '${prices.first} \$';
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = language != 'en';

    return Directionality(
      textDirection:
          isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF142C40),
          foregroundColor: Colors.white,
          title: const Text(
            'DUHOK BUILD',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButton<String>(
                value: language,
                dropdownColor: Colors.white,
                underline: const SizedBox(),
                style: const TextStyle(color: Colors.white),
                iconEnabledColor: Colors.white,
                items: const [
                  DropdownMenuItem(
                    value: 'ku',
                    child: Text('کوردی'),
                  ),
                  DropdownMenuItem(
                    value: 'ar',
                    child: Text('العربية'),
                  ),
                  DropdownMenuItem(
                    value: 'en',
                    child: Text('English'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      language = value;
                    });
                  }
                },
              ),
            ),
          ],
        ),

        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1150,
            ),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(
                  t(
                    'بەخێربێیت بۆ Duhok Build',
                    'مرحباً بك في Duhok Build',
                    'Welcome to Duhok Build',
                  ),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF142C40),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  t(
                    'باشترین نرخەکانی کەرەستەی بیناسازی لە یەک شوێن.',
                    'أفضل أسعار مواد البناء في مكان واحد.',
                    'Compare construction material prices in one place.',
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 25),

                TextField(
                  onChanged: (value) {
                    setState(() {
                      search = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: t(
                      'بگەڕێ بۆ کەرەستەی بیناسازی...',
                      'ابحث عن مواد البناء...',
                      'Search construction materials...',
                    ),
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: const Color(0xFF142C40),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.apartment,
                        color: Color(0xFFD99B46),
                        size: 45,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        t(
                          'بە ژیری بینا دروست بکە، بە باشترین نرخ بکڕە.',
                          'ابنِ بذكاء واشترِ بأفضل الأسعار.',
                          'Build Smarter. Buy Better.',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t(
                          'فرۆشیاران بدۆزەرەوە و نرخەکان بەراورد بکە.',
                          'اكتشف الموردين وقارن الأسعار.',
                          'Find suppliers and compare prices.',
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  t(
                    'بەشەکانی کەرەستەکان (${categories.length})',
                    'أقسام مواد البناء (${categories.length})',
                    'Construction Categories (${categories.length})',
                  ),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF142C40),
                  ),
                ),

                const SizedBox(height: 15),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(
                        t('هەمووی', 'الكل', 'All'),
                      ),
                      selected: selectedCategory == 'all',
                      onSelected: (_) {
                        setState(() {
                          selectedCategory = 'all';
                        });
                      },
                    ),

                    ...categories.map((category) {
                      final id = category['id'].toString();

                      return ChoiceChip(
                        label: Text(
                          pickName(category, language),
                        ),
                        selected: selectedCategory == id,
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = id;
                          });
                        },
                      );
                    }),
                  ],
                ),

                const SizedBox(height: 30),

                Text(
                  t(
                    'کەرەستەی بیناسازی (${visibleProducts.length})',
                    'مواد البناء (${visibleProducts.length})',
                    'Construction Materials (${visibleProducts.length})',
                  ),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF142C40),
                  ),
                ),

                const SizedBox(height: 15),

                if (visibleProducts.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 50,
                          color: Color(0xFFD99B46),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          t(
                            'هێشتا هیچ کەرەستەیەک زیاد نەکراوە.',
                            'لم تتم إضافة مواد بعد.',
                            'No construction materials have been added yet.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t(
                            'فرۆشیارێک دەبێت بەرهەمەکانی زیاد بکات.',
                            'يجب على المورد إضافة منتجاته.',
                            'A supplier needs to add products first.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          constraints.maxWidth > 700 ? 3 : 2;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: visibleProducts.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.85,
                        ),
                        itemBuilder: (context, index) {
                          final product =
                              visibleProducts[index];

                          final imageUrl =
                              product['image_url']?.toString() ?? '';

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: imageUrl.isNotEmpty
                                      ? Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return const Icon(
                                              Icons.inventory_2,
                                              size: 55,
                                              color: Color(0xFFD99B46),
                                            );
                                          },
                                        )
                                      : const Icon(
                                          Icons.inventory_2,
                                          size: 55,
                                          color: Color(0xFFD99B46),
                                        ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pickName(product, language),
                                        maxLines: 2,
                                        overflow:
                                            TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        priceOf(product),
                                        style: const TextStyle(
                                          color: Color(0xFF142C40),
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(
                          'فرۆشیاریت؟',
                          'هل أنت مورد؟',
                          'Are you a supplier?',
                        ),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t(
                          'کاڵاکانت زیاد بکە و بگە بە کڕیارانی زیاتر.',
                          'أضف منتجاتك للوصول إلى المزيد من العملاء.',
                          'List your products and reach more customers.',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: Text(
                    'Duhok Build © 2026',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
