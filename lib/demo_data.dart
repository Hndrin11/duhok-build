
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================
// DUHOK BUILD - DEMO DATA AND SUPABASE DATA
// ============================================================

// ---------- Category icons ----------

final Map<String, IconData> categoryIcons = {
  'cement': Icons.inventory_2,
  'steel': Icons.construction,
  'blocks': Icons.grid_view,
  'sand': Icons.grain,
  'tiles': Icons.grid_on,
  'paint': Icons.format_paint,
  'plumbing': Icons.plumbing,
  'electrical': Icons.electrical_services,
  'wood': Icons.forest,
  'doors': Icons.door_front_door,
  'insulation': Icons.layers,
  'tools': Icons.handyman,
};

// ---------- Category ID normalization ----------

String normalizeCategoryId(dynamic value) {
  final id = value?.toString().trim().toLowerCase() ?? '';

  const aliases = {
    'block': 'blocks',
    'blocks': 'blocks',
    'بلوك': 'blocks',
    'بلۆک': 'blocks',
    'cement': 'cement',
    'سیمەنت': 'cement',
    'أسمنت': 'cement',
    'steel': 'steel',
    'iron': 'steel',
    'ئاسن': 'steel',
    'حديد': 'steel',
    'sand': 'sand',
    'gravel': 'sand',
    'لم': 'sand',
    'رمل': 'sand',
    'tiles': 'tiles',
    'ceramic': 'tiles',
    'کاشی': 'tiles',
    'paint': 'paint',
    'ڕەنگ': 'paint',
    'دهانات': 'paint',
    'plumbing': 'plumbing',
    'لولەکێشی': 'plumbing',
    'سباكة': 'plumbing',
    'electrical': 'electrical',
    'کارەبا': 'electrical',
    'كهربائيات': 'electrical',
    'wood': 'wood',
    'دار': 'wood',
    'خشب': 'wood',
    'doors': 'doors',
    'دەرگا': 'doors',
    'أبواب': 'doors',
    'insulation': 'insulation',
    'ئیزۆلاسیۆن': 'insulation',
    'عزل': 'insulation',
    'tools': 'tools',
    'ئامراز': 'tools',
    'أدوات': 'tools',
  };

  return aliases[id] ?? id;
}

// ---------- Categories ----------

final List<Map<String, dynamic>> categories = [
  {'id': 'cement', 'icon': Icons.inventory_2, 'ku': 'سیمەنت', 'ar': 'أسمنت', 'en': 'Cement'},
  {'id': 'steel', 'icon': Icons.construction, 'ku': 'ئاسن', 'ar': 'حديد', 'en': 'Steel'},
  {'id': 'blocks', 'icon': Icons.grid_view, 'ku': 'بلۆک', 'ar': 'بلوك', 'en': 'Blocks'},
  {'id': 'sand', 'icon': Icons.grain, 'ku': 'لم و زیخ', 'ar': 'رمل وحصى', 'en': 'Sand & Gravel'},
  {'id': 'tiles', 'icon': Icons.grid_on, 'ku': 'کاشی و سیرامیک', 'ar': 'بلاط وسيراميك', 'en': 'Tiles & Ceramic'},
  {'id': 'paint', 'icon': Icons.format_paint, 'ku': 'ڕەنگ', 'ar': 'دهانات', 'en': 'Paint'},
  {'id': 'plumbing', 'icon': Icons.plumbing, 'ku': 'لولەکێشی', 'ar': 'سباكة', 'en': 'Plumbing'},
  {'id': 'electrical', 'icon': Icons.electrical_services, 'ku': 'کارەبا', 'ar': 'كهربائيات', 'en': 'Electrical'},
  {'id': 'wood', 'icon': Icons.forest, 'ku': 'دار', 'ar': 'خشب', 'en': 'Wood'},
  {'id': 'doors', 'icon': Icons.door_front_door, 'ku': 'دەرگا و پەنجەرە', 'ar': 'أبواب ونوافذ', 'en': 'Doors & Windows'},
  {'id': 'insulation', 'icon': Icons.layers, 'ku': 'ئیزۆلاسیۆن', 'ar': 'عزل', 'en': 'Insulation'},
  {'id': 'tools', 'icon': Icons.handyman, 'ku': 'کەرەستە و ئامراز', 'ar': 'عدد وأدوات', 'en': 'Tools'},
];

// ---------- Units ----------

final Map<String, Map<String, String>> unitNames = {
  'bag': {'ku': 'بە کیسە', 'ar': 'للكيس', 'en': 'per bag'},
  'ton': {'ku': 'بە تەن', 'ar': 'للطن', 'en': 'per ton'},
  'piece': {'ku': 'بە دانە', 'ar': 'للقطعة', 'en': 'per piece'},
  'cubic': {'ku': 'بە مەتر سێجا', 'ar': 'للمتر المكعب', 'en': 'per cubic meter'},
  'sqm': {'ku': 'بە مەتر دووجا', 'ar': 'للمتر المربع', 'en': 'per square meter'},
  'bucket': {'ku': 'بە سەتڵ', 'ar': 'للدلو', 'en': 'per bucket'},
  'roll': {'ku': 'بە ڕۆڵ', 'ar': 'للرول', 'en': 'per roll'},
};

// ---------- Demo products ----------

final List<Map<String, dynamic>> productsList = [
  {'id': 'p1', 'category': 'cement', 'unit': 'bag', 'ku': 'سیمەنتی ئاسایی', 'ar': 'أسمنت عادي', 'en': 'Regular Cement'},
  {'id': 'p2', 'category': 'steel', 'unit': 'ton', 'ku': 'ئاسنی بیناسازی', 'ar': 'حديد تسليح', 'en': 'Rebar Steel'},
  {'id': 'p3', 'category': 'blocks', 'unit': 'piece', 'ku': 'بلۆکی ٢٠ سم', 'ar': 'بلوك 20 سم', 'en': 'Block 20 cm'},
  {'id': 'p4', 'category': 'sand', 'unit': 'cubic', 'ku': 'لم', 'ar': 'رمل', 'en': 'Sand'},
  {'id': 'p5', 'category': 'sand', 'unit': 'cubic', 'ku': 'زیخ', 'ar': 'حصى', 'en': 'Gravel'},
  {'id': 'p6', 'category': 'tiles', 'unit': 'sqm', 'ku': 'کاشی زەوی', 'ar': 'بلاط أرضيات', 'en': 'Floor Tiles'},
  {'id': 'p7', 'category': 'paint', 'unit': 'bucket', 'ku': 'ڕەنگی دیوار', 'ar': 'دهان جدران', 'en': 'Wall Paint'},
  {'id': 'p8', 'category': 'plumbing', 'unit': 'piece', 'ku': 'بۆری PVC', 'ar': 'أنبوب PVC', 'en': 'PVC Pipe'},
  {'id': 'p9', 'category': 'electrical', 'unit': 'roll', 'ku': 'وایەری کارەبا', 'ar': 'سلك كهرباء', 'en': 'Electrical Wire'},
  {'id': 'p10', 'category': 'wood', 'unit': 'piece', 'ku': 'تەختەی دار', 'ar': 'لوح خشب', 'en': 'Wood Plank'},
  {'id': 'p11', 'category': 'doors', 'unit': 'piece', 'ku': 'دەرگای ناوەوە', 'ar': 'باب داخلي', 'en': 'Interior Door'},
  {'id': 'p12', 'category': 'insulation', 'unit': 'sqm', 'ku': 'ئیزۆلاسیۆنی گەرمی', 'ar': 'عزل حراري', 'en': 'Thermal Insulation'},
];

// ---------- Demo companies ----------

final List<Map<String, dynamic>> companies = [
  {'id': 'c1', 'name': 'Demo Company 1', 'phone': '07500000001', 'area': 'Duhok'},
  {'id': 'c2', 'name': 'Demo Company 2', 'phone': '07500000002', 'area': 'Duhok'},
  {'id': 'c3', 'name': 'Demo Company 3', 'phone': '07500000003', 'area': 'Zakho'},
  {'id': 'c4', 'name': 'Demo Company 4', 'phone': '07500000004', 'area': 'Duhok'},
];

// ---------- Demo offers ----------

Map<String, dynamic> _offer(
  String productId,
  String companyId,
  double price,
) {
  return {
    'productId': productId,
    'companyId': companyId,
    'price': price,
  };
}

final List<Map<String, dynamic>> offers = [
  _offer('p1', 'c1', 7.5),
  _offer('p1', 'c2', 7.2),
  _offer('p1', 'c3', 7.8),
  _offer('p2', 'c1', 850.0),
  _offer('p2', 'c4', 830.0),
  _offer('p3', 'c1', 0.75),
  _offer('p3', 'c2', 0.70),
  _offer('p3', 'c3', 0.72),
  _offer('p4', 'c2', 25.0),
  _offer('p4', 'c4', 23.0),
  _offer('p5', 'c2', 28.0),
  _offer('p5', 'c4', 27.0),
  _offer('p6', 'c3', 9.0),
  _offer('p6', 'c4', 8.5),
  _offer('p7', 'c1', 22.0),
  _offer('p7', 'c3', 20.0),
  _offer('p8', 'c2', 3.0),
  _offer('p8', 'c3', 2.8),
  _offer('p9', 'c1', 40.0),
  _offer('p9', 'c4', 38.0),
  _offer('p10', 'c2', 6.0),
  _offer('p10', 'c4', 5.5),
  _offer('p11', 'c3', 85.0),
  _offer('p11', 'c1', 90.0),
  _offer('p12', 'c4', 6.5),
  _offer('p12', 'c2', 7.0),
];

// ---------- Load real data from Supabase ----------

Future<void> loadDataFromSupabase() async {
  final client = Supabase.instance.client;

  try {
    debugPrint('Loading Duhok Build data from Supabase...');

    final categoryRows = await client.from('categories').select();
    final productRows = await client.from('products').select();
    final companyRows = await client.from('companies').select();
    final offerRows = await client.from('offers').select();

    // Load company gallery photos too.
    final galleryRows = await client
        .from('company_gallery')
        .select('company_id, image_url')
        .order('created_at', ascending: false);

    debugPrint('Supabase categories received: ${categoryRows.length}');
    debugPrint('Supabase products received: ${productRows.length}');
    debugPrint('Supabase companies received: ${companyRows.length}');
    debugPrint('Supabase gallery photos received: ${galleryRows.length}');

    // Build categories using actual IDs from Supabase.
    final newCategories = categoryRows.map<Map<String, dynamic>>((row) {
      final id = row['id'].toString();

      return {
        'id': id,
        'icon': categoryIcons[normalizeCategoryId(id)] ?? Icons.category,
        'ku': row['name_ku']?.toString() ?? '',
        'ar': row['name_ar']?.toString() ?? '',
        'en': row['name_en']?.toString() ?? '',
      };
    }).toList();

    // Resolve product category against actual category rows.
    String resolveProductCategory(dynamic rawCategory) {
      final raw = rawCategory?.toString().trim() ?? '';

      for (final category in newCategories) {
        if (category['id'].toString() == raw) {
          return category['id'].toString();
        }
      }

      final normalized = normalizeCategoryId(raw);

      for (final category in newCategories) {
        if (normalizeCategoryId(category['id']) == normalized) {
          return category['id'].toString();
        }
      }

      for (final category in newCategories) {
        final names = [
          category['ku'],
          category['ar'],
          category['en'],
        ];

        for (final name in names) {
          if (normalizeCategoryId(name) == normalized) {
            return category['id'].toString();
          }
        }
      }

      return raw;
    }

    final newProducts = productRows.map<Map<String, dynamic>>((row) {
      return {
        'id': row['id'].toString(),
        'category': resolveProductCategory(row['category_id']),
        'unit': row['unit']?.toString() ?? 'piece',
        'ku': row['name_ku']?.toString() ?? '',
        'ar': row['name_ar']?.toString() ?? '',
        'en': row['name_en']?.toString() ?? '',
      };
    }).toList();

    // Group gallery photos by company ID.
    final Map<String, List<String>> galleryByCompany = {};

    for (final photo in galleryRows) {
      final id = photo['company_id'].toString();
      final imageUrl = photo['image_url']?.toString() ?? '';

      if (imageUrl.isNotEmpty) {
        galleryByCompany.putIfAbsent(id, () => []);
        galleryByCompany[id]!.add(imageUrl);
      }
    }

    // Keep company profile fields and gallery images.
    final newCompanies = companyRows.map<Map<String, dynamic>>((row) {
      final id = row['id'].toString();

      return {
        'id': id,
        'name': row['name']?.toString() ?? '',
        'phone': row['phone']?.toString() ?? '',
        'area': row['area']?.toString() ?? '',
        'logo_url': row['logo_url']?.toString() ?? '',
        'cover_url': row['cover_url']?.toString() ?? '',
        'description': row['description']?.toString() ?? '',
        'address': row['address']?.toString() ?? '',
        'gallery': galleryByCompany[id] ?? <String>[],
      };
    }).toList();

    final newOffers = offerRows.map<Map<String, dynamic>>((row) {
      return {
        'productId': row['product_id'].toString(),
        'companyId': row['company_id'].toString(),
        'price': double.tryParse(row['price'].toString()) ?? 0.0,
      };
    }).toList();

    // Keep existing categories if Supabase returns none.
    if (newCategories.isNotEmpty) {
      categories
        ..clear()
        ..addAll(newCategories);
    } else {
      debugPrint(
        'WARNING: Supabase returned no categories. Keeping existing categories.',
      );
    }

    // Replace data with Supabase data.
    productsList
      ..clear()
      ..addAll(newProducts);

    companies
      ..clear()
      ..addAll(newCompanies);

    offers
      ..clear()
      ..addAll(newOffers);

    debugPrint('SUPABASE DATA LOADED');
    debugPrint('Categories: ${categories.length}');
    debugPrint('Products: ${productsList.length}');
    debugPrint('Companies: ${companies.length}');
    debugPrint('Offers: ${offers.length}');

    for (final product in productsList) {
      debugPrint(
        'PRODUCT: ${product['en']} | CATEGORY: ${product['category']}',
      );
    }
  } catch (error, stackTrace) {
    debugPrint('SUPABASE LOAD ERROR: $error');
    debugPrint('$stackTrace');
    rethrow;
  }
}

// ---------- Helper functions ----------

String pickName(Map<String, dynamic> item, String language) {
  if (language == 'ar') {
    return item['ar']?.toString() ?? '';
  }

  if (language == 'en') {
    return item['en']?.toString() ?? '';
  }

  return item['ku']?.toString() ?? '';
}

String unitText(String unitId, String language) {
  final names = unitNames[unitId];

  if (names == null) {
    return unitNames['piece']![language] ?? 'per piece';
  }

  return names[language] ?? names['ku'] ?? '';
}

Map<String, dynamic> companyById(String id) {
  return companies.firstWhere(
    (company) => company['id'].toString() == id.toString(),
    orElse: () => {
      'id': id,
      'name': 'Unknown Company',
      'phone': '',
      'area': '',
      'logo_url': '',
      'cover_url': '',
      'gallery': <String>[],
    },
  );
}

Map<String, dynamic> productById(String id) {
  return productsList.firstWhere(
    (product) => product['id'].toString() == id.toString(),
    orElse: () => {},
  );
}

// All companies selling a product, cheapest first.

List<Map<String, dynamic>> offersForProduct(String productId) {
  final result = offers
      .where(
        (offer) => offer['productId'].toString() == productId.toString(),
      )
      .map((offer) => <String, dynamic>{
            ...offer,
            'company': companyById(offer['companyId'].toString()),
          })
      .toList();

  result.sort(
    (a, b) => (a['price'] as num).compareTo(b['price'] as num),
  );

  return result;
}
