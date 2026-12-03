
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'order_form_page.dart';

class PublicCompanyProfilePage extends StatefulWidget {
  final String companyId;
  final String language;

  const PublicCompanyProfilePage({
    super.key,
    required this.companyId,
    required this.language,
  });

  @override
  State<PublicCompanyProfilePage> createState() =>
      _PublicCompanyProfilePageState();
}

class _PublicCompanyProfilePageState
    extends State<PublicCompanyProfilePage> {
  final supabase = Supabase.instance.client;

  Map<String, dynamic>? company;
  List<Map<String, dynamic>> gallery = [];
  List<Map<String, dynamic>> products = [];
  Map<String, dynamic> prices = {};

  bool loading = true;

  String tr(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  @override
  void initState() {
    super.initState();
    loadCompanyProfile();
  }

  Future<void> loadCompanyProfile() async {
    try {
      final companyData = await supabase
          .from('companies')
          .select()
          .eq('id', widget.companyId)
          .maybeSingle();

      if (companyData == null) {
        throw Exception('Company not found');
      }

      final galleryData = await supabase
          .from('company_gallery')
          .select()
          .eq('company_id', widget.companyId)
          .order('created_at', ascending: false);

      final productData = await supabase
          .from('products')
          .select()
          .eq('company_id', widget.companyId);

      final offerData = await supabase
          .from('offers')
          .select('product_id, price')
          .eq('company_id', widget.companyId);

      final Map<String, dynamic> priceMap = {};

      for (final offer in offerData) {
        priceMap[offer['product_id'].toString()] = offer['price'];
      }

      if (!mounted) return;

      setState(() {
        company = Map<String, dynamic>.from(companyData);
        gallery = List<Map<String, dynamic>>.from(galleryData);
        products = List<Map<String, dynamic>>.from(productData);
        prices = priceMap;
        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  String productName(Map<String, dynamic> product) {
    if (widget.language == 'ar') {
      return (product['name_ar'] ?? '').toString();
    }

    if (widget.language == 'en') {
      return (product['name_en'] ?? '').toString();
    }

    return (product['name_ku'] ?? '').toString();
  }

  Widget networkImage(
    String? url, {
    double? height,
    double? width,
    BoxFit fit = BoxFit.cover,
  }) {
    if (url == null || url.isEmpty) {
      return Container(
        height: height,
        width: width,
        color: Colors.grey.shade200,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: Colors.grey,
          size: 35,
        ),
      );
    }

    return Image.network(
      url,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: width,
          color: Colors.grey.shade200,
          child: const Icon(
            Icons.broken_image_outlined,
            color: Colors.grey,
            size: 35,
          ),
        );
      },
    );
  }

  Widget infoRow(IconData icon, String text) {
    if (text.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF183653), size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: Color(0xFF183653),
        ),
      ),
    );
  }

  // Open the existing order page for this company's product.
  void orderProduct(Map<String, dynamic> product) {
    final price = prices[product['id'].toString()];

    if (price == null || company == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'نرخ بۆ ئەم بەرهەمە بەردەست نییە',
              'السعر غير متوفر لهذا المنتج',
              'Price is unavailable for this product',
            ),
          ),
        ),
      );
      return;
    }

    // Convert database product fields to the format
    // used by the existing order form.
    final orderProduct = <String, dynamic>{
      'id': product['id'],
      'ku': product['name_ku'],
      'ar': product['name_ar'],
      'en': product['name_en'],
      'category': product['category_id'],
      'unit': product['unit'],
    };

    // Include company information in the offer.
    final orderOffer = <String, dynamic>{
      'productId': product['id'],
      'product_id': product['id'],
      'companyId': widget.companyId,
      'company_id': widget.companyId,
      'price': price,
      'company': company,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderFormPage(
          language: widget.language,
          product: orderProduct,
          offer: orderOffer,
        ),
      ),
    );
  }

  Widget productCard(Map<String, dynamic> product) {
    final imageUrl = product['image_url']?.toString();
    final name = productName(product);
    final price = prices[product['id'].toString()];
    final unit = product['unit']?.toString() ?? '';

    return Container(
      width: 175,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(14),
            ),
            child: networkImage(
              imageUrl,
              height: 120,
              width: 175,
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? '-' : name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    price == null
                        ? tr(
                            'نرخ نییە',
                            'السعر غير متوفر',
                            'Price unavailable',
                          )
                        : '$price \$ / $unit',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(
                        Icons.shopping_cart,
                        size: 16,
                      ),
                      label: Text(
                        tr(
                          'داواکردن',
                          'اطلب الآن',
                          'Order Now',
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: price == null
                          ? null
                          : () => orderProduct(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF183653),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = widget.language != 'en';

    if (loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (company == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            tr(
              'پرۆفایلی کۆمپانیا نەدۆزرایەوە',
              'لم يتم العثور على ملف الشركة',
              'Company profile not found',
            ),
          ),
        ),
      );
    }

    final name = company!['name']?.toString() ?? '';
    final phone = company!['phone']?.toString() ?? '';
    final area = company!['area']?.toString() ?? '';
    final address = company!['address']?.toString() ?? '';
    final description = company!['description']?.toString() ?? '';
    final logoUrl = company!['logo_url']?.toString();
    final coverUrl = company!['cover_url']?.toString();

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: AppBar(
          title: Text(name),
          backgroundColor: const Color(0xFF183653),
          foregroundColor: Colors.white,
        ),
        body: RefreshIndicator(
          onRefresh: loadCompanyProfile,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: networkImage(
                      coverUrl,
                      height: 190,
                      width: double.infinity,
                    ),
                  ),
                  Positioned(
                    bottom: -38,
                    left: 20,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: networkImage(
                          logoUrl,
                          height: 85,
                          width: 85,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 48),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    infoRow(Icons.location_on, area),
                    infoRow(Icons.map_outlined, address),
                    infoRow(Icons.phone, phone),
                    if (description.isNotEmpty) ...[
                      const Divider(height: 22),
                      Text(
                        tr(
                          'دەربارەی کۆمپانیا',
                          'عن الشركة',
                          'About company',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(description),
                    ],
                  ],
                ),
              ),

              if (gallery.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: sectionTitle(
                    tr(
                      'وێنەکانی کۆمپانیا',
                      'صور الشركة',
                      'Company gallery',
                    ),
                  ),
                ),
                SizedBox(
                  height: 125,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: gallery.length,
                    itemBuilder: (context, index) {
                      final url =
                          gallery[index]['image_url']?.toString();

                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: networkImage(
                            url,
                            height: 125,
                            width: 150,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: sectionTitle(
                  tr(
                    'بەرهەمەکانی کۆمپانیا',
                    'منتجات الشركة',
                    'Company products',
                  ),
                ),
              ),

              if (products.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      tr(
                        'ئەم کۆمپانیایە هێشتا بەرهەمی نییە',
                        'هذه الشركة ليس لديها منتجات بعد',
                        'This company has no products yet',
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 285,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return productCard(products[index]);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
