
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'demo_data.dart';

class OrderFormPage extends StatefulWidget {
  final String language;
  final Map<String, dynamic> product;
  final Map<String, dynamic> offer;

  const OrderFormPage({
    super.key,
    required this.language,
    required this.product,
    required this.offer,
  });

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _quantityController = TextEditingController();
  final _addressController = TextEditingController();

  bool isLoadingLocation = false;
  String? locationLink;
  String? locationError;

  bool isSending = false;

  // Admin WhatsApp number (Iraq international format).
  static const String adminWhatsAppNumber = '9647505587863';

  String tr(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  Map<String, dynamic> get company =>
      widget.offer['company'] as Map<String, dynamic>;

  double get price => (widget.offer['price'] as num).toDouble();

  double get quantity {
    final text = _quantityController.text.trim().replaceAll(',', '.');
    return double.tryParse(text) ?? 0;
  }

  double get total => price * quantity;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _quantityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // Get customer's GPS location.
  Future<void> getLocation() async {
    setState(() {
      isLoadingLocation = true;
      locationError = null;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw tr(
          'شوێن (GPS) کوژاوەتەوە',
          'خدمة الموقع (GPS) متوقفة',
          'Location service (GPS) is turned off',
        );
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw tr(
          'ڕێگەت نەدا بە ئەپەکە شوێنەکەت ببینێت',
          'لم تسمح للتطبيق بالوصول إلى موقعك',
          'Location permission was not allowed',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        locationLink =
            'https://www.google.com/maps?q=${position.latitude},${position.longitude}';
        isLoadingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locationError = e is String
            ? e
            : tr(
                'نەتوانرا شوێن بدۆزرێتەوە. دووبارە هەوڵ بدەوە یان ناونیشان بنووسە.',
                'تعذر تحديد الموقع. حاول مرة أخرى أو اكتب العنوان.',
                'Could not get location. Try again or type your address.',
              );

        isLoadingLocation = false;
      });
    }
  }

  // Convert Iraqi phone numbers to international format.
  String normalizeWhatsAppNumber(String rawNumber) {
    String number = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');

    if (number.startsWith('00')) {
      number = number.substring(2);
    }

    if (number.startsWith('0')) {
      number = number.substring(1);
    }

    if (!number.startsWith('964')) {
      number = '964$number';
    }

    return number;
  }

  // Prepare the order message.
  String buildOrderMessage() {
    final address = _addressController.text.trim();

    return '''
Duhok Build - New Order

Product: ${pickName(widget.product, widget.language)}
Company: ${company['name']}
Quantity: ${_quantityController.text.trim()}
Unit price: $price USD
Estimated total: ${total.toStringAsFixed(2)} USD

Customer name: ${_nameController.text.trim()}
Customer phone: ${_phoneController.text.trim()}
Address: ${address.isEmpty ? 'Not provided' : address}
Location: ${locationLink ?? 'Not provided'}
''';
  }

  // Open WhatsApp for a specific recipient.
  Future<bool> openWhatsApp(String rawNumber) async {
    final number = normalizeWhatsAppNumber(rawNumber);

    if (number.length < 11) {
      return false;
    }

    final url = Uri.https(
      'wa.me',
      '/$number',
      {'text': buildOrderMessage()},
    );

    return await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }

  // Save order in Supabase.
  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (isSending) {
      return;
    }

    setState(() {
      isSending = true;
    });

    final address = _addressController.text.trim();

    try {
      await Supabase.instance.client.from('orders').insert({
        'product_id': widget.product['id'],
        'company_id': company['id'],
        'quantity': quantity,
        'unit_price': price,
        'customer_name': _nameController.text.trim(),
        'customer_phone': _phoneController.text.trim(),
        'address': address.isEmpty ? null : address,
        'location_link': locationLink,
      }).timeout(const Duration(seconds: 15));

      if (!mounted) return;

      setState(() {
        isSending = false;
      });

      // Show the two WhatsApp send options.
      showSuccessDialog();
    } catch (e) {
      debugPrint('ORDER ERROR: $e');

      if (!mounted) return;

      setState(() {
        isSending = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            tr(
              'داواکارییەکە نەنێردرا. ئینتەرنێتەکەت بپشکنە و دووبارە هەوڵ بدەوە.',
              'لم يتم إرسال الطلب. تحقق من الإنترنت وحاول مرة أخرى.',
              'The order was not sent. Check your internet and try again.',
            ),
          ),
        ),
      );
    }
  }

  // Success dialog with separate company and admin buttons.
  void showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 56,
          ),
          title: Text(
            tr(
              'داواکارییەکە تۆمار کرا',
              'تم تسجيل الطلب',
              'Order saved successfully',
            ),
          ),
          content: Text(
            tr(
              'ئێستا داواکارییەکە بۆ کۆمپانیا و ئەدمین بنێرە بە دوو هەنگاو.',
              'أرسل الطلب الآن إلى الشركة والمسؤول بخطوتين.',
              'Now send the order to the company and admin in two steps.',
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                final companyPhone =
                    company['phone']?.toString() ?? '';

                final opened = await openWhatsApp(companyPhone);

                if (!opened && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'ژمارەی WhatsApp ـی کۆمپانیا دروست نییە.',
                          'رقم واتساب الشركة غير صحيح.',
                          'Company WhatsApp number is invalid.',
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.business),
              label: Text(
                tr(
                  '١. ناردن بۆ کۆمپانیا',
                  '١. إرسال إلى الشركة',
                  '1. Send to company',
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final opened =
                    await openWhatsApp(adminWhatsAppNumber);

                if (!opened && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr(
                          'WhatsApp نەکرایەوە.',
                          'تعذر فتح واتساب.',
                          'Could not open WhatsApp.',
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.admin_panel_settings),
              label: Text(
                tr(
                  '٢. ناردن بۆ ئەدمین',
                  '٢. إرسال إلى المسؤول',
                  '2. Send to admin',
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: Text(tr('تەواو', 'تم', 'Done')),
            ),
          ],
        );
      },
    );
  }

  InputDecoration fieldStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = widget.language != 'en';
    final unit = unitText(widget.product['unit'], widget.language);

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: AppBar(
          backgroundColor: const Color(0xFF183653),
          foregroundColor: Colors.white,
          title: Text(
            tr('فۆرمی داواکاری', 'نموذج الطلب', 'Order form'),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF183653),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pickName(widget.product, widget.language),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              company['name'],
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$price \$ $unit',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Quantity
                      TextFormField(
                        controller: _quantityController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: fieldStyle(
                          tr('بڕ', 'الكمية', 'Quantity'),
                          Icons.numbers,
                        ),
                        onChanged: (_) {
                          setState(() {});
                        },
                        validator: (value) {
                          final number = double.tryParse(
                            (value ?? '').trim().replaceAll(',', '.'),
                          );

                          if (number == null || number <= 0) {
                            return tr(
                              'تکایە بڕێکی دروست بنووسە',
                              'الرجاء إدخال كمية صحيحة',
                              'Please enter a valid quantity',
                            );
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 10),

                      // Estimated total
                      if (quantity > 0)
                        Text(
                          '${tr('کۆی نرخ (نزیکەیی)', 'المجموع (تقريبي)', 'Estimated total')}: ${total.toStringAsFixed(2)} \$',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),

                      const SizedBox(height: 15),

                      // Customer name
                      TextFormField(
                        controller: _nameController,
                        decoration: fieldStyle(
                          tr('ناوی تەواو', 'الاسم الكامل', 'Full name'),
                          Icons.person,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return tr(
                              'تکایە ناو بنووسە',
                              'الرجاء إدخال الاسم',
                              'Please enter your name',
                            );
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      // Phone number
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: fieldStyle(
                          tr('ژمارەی مۆبایل', 'رقم الهاتف', 'Phone number'),
                          Icons.phone,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 10) {
                            return tr(
                              'تکایە ژمارەیەکی دروست بنووسە',
                              'الرجاء إدخال رقم صحيح',
                              'Please enter a valid phone number',
                            );
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      // Address
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        decoration: fieldStyle(
                          tr(
                            'ناونیشان یان نیشانەی شوێن (ئارەزوومەندانە)',
                            'العنوان أو علامة مميزة (اختياري)',
                            'Address or landmark (optional)',
                          ),
                          Icons.home,
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Location button
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed:
                            isLoadingLocation ? null : getLocation,
                        icon: isLoadingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                locationLink == null
                                    ? Icons.my_location
                                    : Icons.check_circle,
                                color: locationLink == null
                                    ? null
                                    : Colors.green,
                              ),
                        label: Text(
                          locationLink == null
                              ? tr(
                                  'شوێنەکەم بنێرە',
                                  'أرسل موقعي',
                                  'Share my location',
                                )
                              : tr(
                                  'شوێن وەرگیرا ✓',
                                  'تم تحديد الموقع ✓',
                                  'Location captured ✓',
                                ),
                        ),
                      ),

                      if (locationError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            locationError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),

                      const SizedBox(height: 25),

                      // Send order button
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF183653),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: isSending ? null : submit,
                          icon: isSending
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send),
                          label: Text(
                            tr(
                              'ناردنی داواکاری',
                              'إرسال الطلب',
                              'Send order',
                            ),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
