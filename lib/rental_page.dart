
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'rental_provider_register_page.dart' as provider_auth;

const Color rentalGold = Color(0xFFD6A84F);
const Color rentalBlack = Color(0xFF171717);
const Color rentalCard = Color(0xFF242424);

class RentalPage extends StatefulWidget {
  final String language;
  final ValueChanged<String> onLanguageChanged;

  const RentalPage({
    super.key,
    this.language = 'ku',
    required this.onLanguageChanged,
  });

  @override
  State<RentalPage> createState() => _RentalPageState();
}

class _RentalPageState extends State<RentalPage> {
  final supabase = Supabase.instance.client;

  late String language;
  late Future<List<Map<String, dynamic>>> rentalsFuture;

  @override
  void initState() {
    super.initState();
    language = widget.language;
    rentalsFuture = loadRentals();
  }

  String tr(String ku, String ar, String en) {
    if (language == 'ar') return ar;
    if (language == 'en') return en;
    return ku;
  }

  Future<List<Map<String, dynamic>>> loadRentals() async {
    final response = await supabase
        .from('rental_listings')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> refreshRentals() async {
    setState(() {
      rentalsFuture = loadRentals();
    });
    await rentalsFuture;
  }

  Future<void> showRentalRequest(Map<String, dynamic> item) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final locationController = TextEditingController();
    final durationController = TextEditingController(text: '1');
    final noteController = TextEditingController();

    DateTime selectedDate = DateTime.now().add(
      const Duration(days: 1),
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: rentalCard,
              title: Text(
                tr(
                  'داوای کرێکردنی ئامێر',
                  'طلب استئجار معدات',
                  'Equipment Rental Request',
                ),
                style: const TextStyle(color: rentalGold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    requestField(
                      nameController,
                      tr('ناوی تەواو', 'الاسم الكامل', 'Full name'),
                    ),
                    requestField(
                      phoneController,
                      tr('ژمارەی مۆبایل', 'رقم الهاتف', 'Phone number'),
                    ),
                    requestField(
                      locationController,
                      tr('شوێنی کار', 'موقع العمل', 'Work location'),
                    ),
                    requestField(
                      durationController,
                      tr(
                        'ماوەی کرێ (بە ڕۆژ)',
                        'مدة الإيجار (بالأيام)',
                        'Rental duration (days)',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        tr(
                          'بەرواری پێویست',
                          'تاريخ الحاجة',
                          'Required date',
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        '${selectedDate.year}/${selectedDate.month}/${selectedDate.day}',
                        style: const TextStyle(color: rentalGold),
                      ),
                      trailing: const Icon(
                        Icons.calendar_month,
                        color: rentalGold,
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );

                        if (date != null) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),
                    requestField(
                      noteController,
                      tr(
                        'تێبینی (ئارەزوومەندانە)',
                        'ملاحظات (اختياري)',
                        'Note (optional)',
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    tr('داخستن', 'إغلاق', 'Close'),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rentalGold,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty ||
                        phoneController.text.trim().isEmpty ||
                        locationController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              'تکایە خانە پێویستەکان پڕ بکەرەوە',
                              'يرجى ملء الحقول المطلوبة',
                              'Please fill in the required fields',
                            ),
                          ),
                        ),
                      );
                      return;
                    }

                    final duration =
                        int.tryParse(durationController.text.trim()) ?? 1;

                    if (duration < 1) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              'ماوەی کرێ دەبێت زیاتر لە سفر بێت',
                              'يجب أن تكون مدة الإيجار أكبر من صفر',
                              'Rental duration must be greater than zero',
                            ),
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      await supabase.from('rental_requests').insert({
                        'listing_id': item['id'],
                        'provider_id': item['provider_id'],
                        'customer_user_id': supabase.auth.currentUser?.id,
                        'customer_name': nameController.text.trim(),
                        'customer_phone': phoneController.text.trim(),
                        'needed_location': locationController.text.trim(),
                        'rental_date':
                            selectedDate.toIso8601String().split('T').first,
                        'duration_days': duration,
                        'customer_note': noteController.text.trim(),
                      });

                      if (!mounted) return;

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              'داواکارییەکەت بە سەرکەوتوویی نێردرا',
                              'تم إرسال طلبك بنجاح',
                              'Your request was sent successfully',
                            ),
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${tr('هەڵە ڕوویدا', 'حدث خطأ', 'An error occurred')}: $e',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text(
                    tr(
                      'ناردنی داواکاری',
                      'إرسال الطلب',
                      'Send request',
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();
    locationController.dispose();
    durationController.dispose();
    noteController.dispose();
  }

  Widget requestField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        textDirection: language == 'en'
            ? TextDirection.ltr
            : TextDirection.rtl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: rentalBlack,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: rentalGold),
          ),
        ),
      ),
    );
  }

  Widget rentalCardWidget(Map<String, dynamic> item) {
    final imageUrl = item['image_url']?.toString() ?? '';
    final name = item['equipment_name']?.toString() ?? 'ئامێر';
    final type = item['equipment_type']?.toString() ?? '';
    final location = item['location']?.toString() ?? '';
    final price = item['rental_price']?.toString() ?? '';
    final unit = item['price_unit']?.toString() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: rentalCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: rentalGold.withValues(alpha: 0.25),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 135,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.construction,
                      color: rentalGold,
                      size: 55,
                    ),
                  )
                : const Icon(
                    Icons.construction,
                    color: rentalGold,
                    size: 55,
                  ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 15,
                        color: rentalGold,
                      ),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '$price IQD / $unit',
                    style: const TextStyle(
                      color: rentalGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: rentalGold,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                      ),
                      onPressed: () => showRentalRequest(item),
                      child: Text(
                        tr(
                          'داوای کرێکردن',
                          'طلب الاستئجار',
                          'Request rental',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
    return Directionality(
      textDirection:
          language == 'en' ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: rentalBlack,
        appBar: AppBar(
          backgroundColor: rentalBlack,
          foregroundColor: rentalGold,
          title: Text(
            tr(
              'کرێدانی ئامێر',
              'تأجير المعدات',
              'Equipment Rental',
            ),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              onPressed: refreshRentals,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: refreshRentals,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: rentalsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: rentalGold,
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    '${tr('هەڵە لە وەرگرتنی زانیارییەکان', 'خطأ في تحميل البيانات', 'Error loading data')}: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }

              final rentals = snapshot.data ?? [];

              if (rentals.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 150),
                    const Icon(
                      Icons.construction,
                      color: rentalGold,
                      size: 65,
                    ),
                    const SizedBox(height: 15),
                    Center(
                      child: Text(
                        tr(
                          'هیچ ئامێرێک بەردەست نییە',
                          'لا توجد معدات متاحة حالياً',
                          'No equipment available',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: rentals.length,
                gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 345,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  return rentalCardWidget(rentals[index]);
                },
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: rentalGold,
          foregroundColor: Colors.black,
          icon: const Icon(Icons.add_business),
          label: Text(
            tr(
              'بوون بە خاوەنی ئامێر',
              'سجّل كمؤجر معدات',
              'Register as equipment provider',
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const provider_auth.RentalProviderAuthPage(),
              ),
            );
          },
        ),
      ),
    );
  }
}
