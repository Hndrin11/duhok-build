
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'product_form_page.dart';
import 'company_profile_page.dart';
import 'supplier_orders_page.dart';
import 'advertisement_form_page.dart';

class SupplierDashboardPage extends StatefulWidget {
  final String language;
  final String companyName;
  final String companyId;

  const SupplierDashboardPage({
    super.key,
    required this.language,
    required this.companyName,
    required this.companyId,
  });

  @override
  State<SupplierDashboardPage> createState() =>
      _SupplierDashboardPageState();
}

class _SupplierDashboardPageState extends State<SupplierDashboardPage> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> myProducts = [];
  List<Map<String, dynamic>> myAdvertisements = [];

  Map<String, dynamic> productPrices = {};

  bool isLoading = true;

  String getText(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final companyId = widget.companyId;

      final data = await supabase
          .from('products')
          .select()
          .eq('company_id', companyId)
          .order('name_en');

      final offers = await supabase
          .from('offers')
          .select('product_id, price')
          .eq('company_id', companyId);

      final advertisements = await supabase
          .from('advertisements')
          .select('id, title, message, status, is_active')
          .eq('company_id', companyId)
          .order('created_at', ascending: false);

      final Map<String, dynamic> prices = {};

      for (final offer in offers) {
        prices[offer['product_id'].toString()] = offer['price'];
      }

      if (!mounted) return;

      setState(() {
        myProducts = List<Map<String, dynamic>>.from(data);
        productPrices = prices;
        myAdvertisements =
            List<Map<String, dynamic>>.from(advertisements);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> openCompanyProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompanyProfilePage(
          language: widget.language,
        ),
      ),
    );
  }

  Future<void> openOrders() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SupplierOrdersPage(
          language: widget.language,
        ),
      ),
    );
  }

  Future<void> openAdvertisementForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdvertisementFormPage(
          language: widget.language,
        ),
      ),
    );

    await loadProducts();
  }

  Future<void> addProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormPage(
          language: widget.language,
        ),
      ),
    );

    if (result != null) {
      await loadProducts();
    }
  }

  Future<void> deleteProduct(
    Map<String, dynamic> product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          getText(
            'سڕینەوەی بەرهەم',
            'حذف المنتج',
            'Delete product',
          ),
        ),
        content: Text(
          getText(
            'دڵنیایت لە سڕینەوەی ئەم بەرهەمە؟',
            'هل أنت متأكد من حذف هذا المنتج؟',
            'Are you sure you want to delete this product?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              getText('نەخێر', 'لا', 'Cancel'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              getText('بەڵێ', 'نعم', 'Delete'),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await supabase
          .from('products')
          .delete()
          .eq('id', product['id'])
          .eq('company_id', widget.companyId);

      await loadProducts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              getText(
                'بەرهەمەکە سڕایەوە',
                'تم حذف المنتج',
                'Product deleted',
              ),
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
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

  String unitName(String unit) {
    const units = {
      'bag': ['کیس', 'كيس', 'Bag'],
      'ton': ['تەن', 'طن', 'Ton'],
      'piece': ['دانە', 'قطعة', 'Piece'],
      'cubic': ['مەتر سێجا', 'متر مكعب', 'Cubic meter'],
      'sqm': ['مەتر دووجا', 'متر مربع', 'Square meter'],
      'bucket': ['سەتڵ', 'دلو', 'Bucket'],
      'roll': ['تۆپ', 'لفة', 'Roll'],
    };

    final values = units[unit];

    if (values == null) return unit;

    if (widget.language == 'ar') return values[1];
    if (widget.language == 'en') return values[2];

    return values[0];
  }

  Widget productCard(Map<String, dynamic> product) {
    final imageUrl =
        product['image_url']?.toString() ?? '';

    final unit = (product['unit'] ?? '').toString();

    final category =
        (product['category_id'] ?? '-').toString();

    final price =
        productPrices[product['id'].toString()];

    final parsedPrice =
        double.tryParse(price?.toString() ?? '');

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      width: 95,
                      height: 105,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return Container(
                          width: 95,
                          height: 105,
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.broken_image,
                            size: 35,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 95,
                      height: 105,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.inventory_2,
                        size: 35,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName(product).isEmpty
                        ? 'Unnamed product'
                        : productName(product),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${getText('بەش', 'الفئة', 'Category')}: $category',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${getText('یەکە', 'الوحدة', 'Unit')}: ${unitName(unit)}',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    parsedPrice == null
                        ? getText(
                            'نرخ دانەنراوە',
                            'لم يحدد السعر',
                            'Price not set',
                          )
                        : '${getText('نرخ', 'السعر', 'Price')}: ${parsedPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: getText('سڕینەوە', 'حذف', 'Delete'),
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              onPressed: () => deleteProduct(product),
            ),
          ],
        ),
      ),
    );
  }

  // Supplier can view advertisement status, but cannot control it.
  Widget advertisementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getText(
            'ڕیکلامەکانم',
            'إعلاناتي',
            'My Advertisements',
          ),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        if (myAdvertisements.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              getText(
                'هێشتا هیچ ڕیکلامێکت نییە',
                'لا توجد إعلانات حتى الآن',
                'You have no advertisements yet',
              ),
            ),
          ),

        ...myAdvertisements.map((ad) {
          final status = ad['status']?.toString() ?? 'pending';
          final active = ad['is_active'] == true;

          String statusText;
          Color statusColor;

          if (status == 'pending') {
            statusText = getText(
              'چاوەڕێی پەسەندکردنی ئەدمینە',
              'بانتظار موافقة المسؤول',
              'Waiting for admin approval',
            );
            statusColor = Colors.orange;
          } else if (status == 'rejected') {
            statusText = getText(
              'ڕیکلامەکە ڕەتکرایەوە',
              'تم رفض الإعلان',
              'Advertisement rejected',
            );
            statusColor = Colors.red;
          } else if (active) {
            statusText = getText(
              'ڕیکلامەکە چالاکە',
              'الإعلان نشط',
              'Advertisement is active',
            );
            statusColor = Colors.green;
          } else {
            statusText = getText(
              'ڕیکلامەکە لەلایەن ئەدمینەوە ناچالاک کراوە',
              'تم إيقاف الإعلان بواسطة المسؤول',
              'Advertisement deactivated by admin',
            );
            statusColor = Colors.grey;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.campaign,
                        size: 30,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ad['title']?.toString() ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(ad['message']?.toString() ?? ''),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: statusColor,
                        size: 11,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.companyName),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: openOrders,
            icon: const Icon(Icons.receipt_long),
            tooltip: getText(
              'داواکارییەکان',
              'الطلبات',
              'Orders',
            ),
          ),
          IconButton(
            onPressed: openAdvertisementForm,
            icon: const Icon(Icons.campaign),
            tooltip: getText(
              'ڕیکلام',
              'الإعلانات',
              'Advertising',
            ),
          ),
          IconButton(
            onPressed: openCompanyProfile,
            icon: const Icon(Icons.business),
            tooltip: getText(
              'پرۆفایلی کۆمپانیا',
              'ملف الشركة',
              'Company Profile',
            ),
          ),
          IconButton(
            onPressed: loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: getText(
              'نوێکردنەوە',
              'تحديث',
              'Refresh',
            ),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadProducts,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  advertisementSection(),

                  Text(
                    getText(
                      'بەرهەمەکانم',
                      'منتجاتي',
                      'My Products',
                    ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (myProducts.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 65,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              getText(
                                'هێشتا هیچ بەرهەمێکت زیاد نەکردووە',
                                'لم تضف أي منتجات بعد',
                                'You have not added any products yet',
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...myProducts.map(
                      (product) => productCard(product),
                    ),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addProduct,
        icon: const Icon(Icons.add),
        label: Text(
          getText(
            'زیادکردنی بەرهەم',
            'إضافة منتج',
            'Add product',
          ),
        ),
      ),
    );
  }
}