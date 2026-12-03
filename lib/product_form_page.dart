
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductFormPage extends StatefulWidget {
  final String language;

  const ProductFormPage({
    super.key,
    required this.language,
  });

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final supabase = Supabase.instance.client;
  final picker = ImagePicker();

  final nameKuController = TextEditingController();
  final nameArController = TextEditingController();
  final nameEnController = TextEditingController();
  final priceController = TextEditingController();

  String selectedCategory = 'cement';
  String selectedUnit = 'bag';
  String selectedCurrency = 'USD';

  XFile? selectedImage;
  Uint8List? imageBytes;

  bool isSaving = false;

  String getText(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  final List<Map<String, String>> categories = [
    {'id': 'cement', 'ku': 'سیمەنت', 'ar': 'أسمنت', 'en': 'Cement'},
    {'id': 'steel', 'ku': 'ئاسن', 'ar': 'حديد', 'en': 'Steel'},
    {'id': 'blocks', 'ku': 'بلۆک', 'ar': 'بلوك', 'en': 'Blocks'},
    {'id': 'sand', 'ku': 'لم', 'ar': 'رمل', 'en': 'Sand'},
    {'id': 'tiles', 'ku': 'کاشی', 'ar': 'سيراميك', 'en': 'Tiles'},
    {'id': 'paint', 'ku': 'بۆیە', 'ar': 'صبغ', 'en': 'Paint'},
    {'id': 'plumbing', 'ku': 'ئاوڕۆ', 'ar': 'سباكة', 'en': 'Plumbing'},
    {'id': 'electrical', 'ku': 'کارەبا', 'ar': 'كهرباء', 'en': 'Electrical'},
    {'id': 'wood', 'ku': 'دار', 'ar': 'خشب', 'en': 'Wood'},
    {'id': 'doors', 'ku': 'دەرگا', 'ar': 'أبواب', 'en': 'Doors'},
    {'id': 'insulation', 'ku': 'عایق', 'ar': 'عازل', 'en': 'Insulation'},
    {'id': 'tools', 'ku': 'ئامراز', 'ar': 'أدوات', 'en': 'Tools'},
  ];

  final List<Map<String, String>> units = [
    {'id': 'bag', 'ku': 'کیس', 'ar': 'كيس', 'en': 'Bag'},
    {'id': 'ton', 'ku': 'تەن', 'ar': 'طن', 'en': 'Ton'},
    {'id': 'piece', 'ku': 'دانە', 'ar': 'قطعة', 'en': 'Piece'},
    {'id': 'cubic', 'ku': 'مەتر سێجا', 'ar': 'متر مكعب', 'en': 'Cubic meter'},
    {'id': 'sqm', 'ku': 'مەتر دووجا', 'ar': 'متر مربع', 'en': 'Square meter'},
    {'id': 'bucket', 'ku': 'سەتڵ', 'ar': 'دلو', 'en': 'Bucket'},
    {'id': 'roll', 'ku': 'تووڵ', 'ar': 'لفة', 'en': 'Roll'},
  ];

  String optionName(Map<String, String> item) {
    if (widget.language == 'ar') return item['ar']!;
    if (widget.language == 'en') return item['en']!;
    return item['ku']!;
  }

  @override
  void dispose() {
    nameKuController.dispose();
    nameArController.dispose();
    nameEnController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> pickProductImage() async {
    try {
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImage = image;
        imageBytes = bytes;
      });
    } catch (error) {
      showMessage('Image error: $error');
    }
  }

  Future<void> saveProduct() async {
    final nameKu = nameKuController.text.trim();
    final nameAr = nameArController.text.trim();
    final nameEn = nameEnController.text.trim();

    final price = double.tryParse(
      priceController.text.trim(),
    );

    if (nameKu.isEmpty || nameAr.isEmpty || nameEn.isEmpty) {
      showMessage(
        getText(
          'تکایە ناوی بەرهەم بە هەرسێ زمانەکە پڕ بکەرەوە',
          'يرجى إدخال اسم المنتج باللغات الثلاث',
          'Please enter the product name in all three languages',
        ),
      );
      return;
    }

    if (price == null || !price.isFinite || price <= 0) {
      showMessage(
        getText(
          'تکایە نرخێکی دروست بنووسە',
          'يرجى إدخال سعر صحيح',
          'Please enter a valid price',
        ),
      );
      return;
    }

    if (selectedImage == null || imageBytes == null) {
      showMessage(
        getText(
          'تکایە وێنەی بەرهەم هەڵبژێرە',
          'يرجى اختيار صورة المنتج',
          'Please select a product image',
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    String? productId;
    String? imagePath;
    String? companyId;

    bool productInserted = false;

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please login again');
      }

      final company = await supabase
          .from('companies')
          .select('id, is_active')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (company == null || company['is_active'] != true) {
        throw Exception('Company account is not active');
      }

      companyId = company['id'].toString();

      productId = DateTime.now()
          .microsecondsSinceEpoch
          .toString();

      final extension = selectedImage!.name.contains('.')
          ? selectedImage!.name.split('.').last.toLowerCase()
          : 'jpg';

      final contentType = extension == 'png'
          ? 'image/png'
          : extension == 'webp'
              ? 'image/webp'
              : 'image/jpeg';

      imagePath = '$companyId/$productId.$extension';

      // Upload image to product-images bucket.
      await supabase.storage
          .from('product-images')
          .uploadBinary(
            imagePath,
            imageBytes!,
            fileOptions: FileOptions(
              contentType: contentType,
              upsert: false,
            ),
          );

      final imageUrl = supabase.storage
          .from('product-images')
          .getPublicUrl(imagePath);

      // Save product and its fixed price.
      await supabase.from('products').insert({
        'id': productId,
        'company_id': companyId,
        'category_id': selectedCategory,
        'unit': selectedUnit,
        'name_ku': nameKu,
        'name_ar': nameAr,
        'name_en': nameEn,
        'image_url': imageUrl,
        'price': price,
        'currency': selectedCurrency,
      });

      productInserted = true;

      // Keep the existing offers record for compatibility.
      await supabase.from('offers').insert({
        'product_id': productId,
        'company_id': companyId,
        'price': price,
      });

      if (!mounted) return;

      showMessage(
        getText(
          'بەرهەمەکە بە سەرکەوتوویی زیاد کرا',
          'تمت إضافة المنتج بنجاح',
          'Product added successfully',
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      // Delete the product if saving the complete operation failed.
      if (productInserted && productId != null) {
        try {
          await supabase
              .from('products')
              .delete()
              .eq('id', productId);
        } catch (_) {}
      }

      // Remove uploaded image if saving failed.
      if (imagePath != null) {
        try {
          await supabase.storage
              .from('product-images')
              .remove([imagePath]);
        } catch (_) {}
      }

      showMessage(
        '${getText('هەڵە ڕوویدا', 'حدث خطأ', 'An error occurred')}: $error',
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          getText(
            'زیادکردنی بەرهەم',
            'إضافة منتج',
            'Add Product',
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 65,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),

            // Product image
            Text(
              getText(
                'وێنەی بەرهەم',
                'صورة المنتج',
                'Product image',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            GestureDetector(
              onTap: isSaving ? null : pickProductImage,
              child: Container(
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          imageBytes!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo_outlined,
                            size: 50,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            getText(
                              'وێنە هەڵبژێرە',
                              'اختر صورة',
                              'Choose product image',
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 20),

            buildTextField(
              label: 'ناوی بەرهەم بە کوردی',
              controller: nameKuController,
            ),

            buildTextField(
              label: 'اسم المنتج بالعربية',
              controller: nameArController,
            ),

            buildTextField(
              label: 'Product name in English',
              controller: nameEnController,
            ),

            const SizedBox(height: 8),

            Text(
              getText(
                'بەشی بەرهەم',
                'فئة المنتج',
                'Product category',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedCategory,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category['id'],
                  child: Text(optionName(category)),
                );
              }).toList(),
              onChanged: isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => selectedCategory = value);
                      }
                    },
            ),

            const SizedBox(height: 20),

            Text(
              getText('یەکە', 'الوحدة', 'Unit'),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedUnit,
              isExpanded: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: units.map((unit) {
                return DropdownMenuItem<String>(
                  value: unit['id'],
                  child: Text(optionName(unit)),
                );
              }).toList(),
              onChanged: isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => selectedUnit = value);
                      }
                    },
            ),

            const SizedBox(height: 20),

            Text(
              getText(
                'دراوی نرخ',
                'عملة السعر',
                'Price currency',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedCurrency,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'USD',
                  child: Text('USD - US Dollar (\$)'),
                ),
                DropdownMenuItem(
                  value: 'IQD',
                  child: Text('IQD - Iraqi Dinar'),
                ),
              ],
              onChanged: isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => selectedCurrency = value);
                      }
                    },
            ),

            const SizedBox(height: 16),

            buildTextField(
              label: getText(
                'نرخ',
                'السعر',
                'Price',
              ),
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: isSaving ? null : saveProduct,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                isSaving
                    ? getText(
                        'چاوەڕێ بکە...',
                        'يرجى الانتظار...',
                        'Saving...',
                      )
                    : getText(
                        'پاشەکەوتکردن',
                        'حفظ المنتج',
                        'Save Product',
                      ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
