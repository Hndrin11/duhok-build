
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color rentalDashGold = Color(0xFFD6A84F);
const Color rentalDashBlack = Color(0xFF171717);
const Color rentalDashCard = Color(0xFF242424);

class RentalProviderDashboardPage extends StatefulWidget {
  const RentalProviderDashboardPage({super.key});

  @override
  State<RentalProviderDashboardPage> createState() =>
      _RentalProviderDashboardPageState();
}

class _RentalProviderDashboardPageState
    extends State<RentalProviderDashboardPage> {
  final supabase = Supabase.instance.client;
  final ImagePicker imagePicker = ImagePicker();

  Map<String, dynamic>? provider;
  List<Map<String, dynamic>> listings = [];

  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('تکایە بچۆ ژوورەوە');

      final profile = await supabase
          .from('rental_providers')
          .select()
          .eq('auth_user_id', user.id)
          .single();

      if (profile['status'] != 'approved') {
        throw Exception('هەژمارەکەت هێشتا پەسەند نەکراوە');
      }

      final data = await supabase
          .from('rental_listings')
          .select()
          .eq('provider_id', profile['id'])
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        provider = profile;
        listings = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('هەڵە: $e')),
      );
    }
  }

  Future<void> chooseImage(
    void Function(XFile?) onSelected,
  ) async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image != null) {
        onSelected(image);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('نەتوانرا وێنە هەڵبژێردرێت: $e')),
      );
    }
  }

  Future<String> uploadImage(XFile image) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('تکایە بچۆ ژوورەوە');

    final Uint8List bytes = await image.readAsBytes();

    final originalName = image.name;
    final extension = originalName.contains('.')
        ? originalName.split('.').last.toLowerCase()
        : 'jpg';

    const allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

    if (!allowedExtensions.contains(extension)) {
      throw Exception('تەنها JPG، PNG یان WEBP پەسەندە');
    }

    if (bytes.length > 5 * 1024 * 1024) {
      throw Exception('قەبارەی وێنە نابێت لە 5MB زیاتر بێت');
    }

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.$extension';

    final filePath = '${user.id}/$fileName';

    final contentType = extension == 'png'
        ? 'image/png'
        : extension == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    await supabase.storage
        .from('rental-equipment')
        .uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: true,
          ),
        );

    return supabase.storage
        .from('rental-equipment')
        .getPublicUrl(filePath);
  }

  Future<void> showListingDialog({
    Map<String, dynamic>? item,
  }) async {
    final isEditing = item != null;

    final name = TextEditingController(
      text: item?['equipment_name']?.toString() ?? '',
    );
    final type = TextEditingController(
      text: item?['equipment_type']?.toString() ?? '',
    );
    final description = TextEditingController(
      text: item?['description']?.toString() ?? '',
    );
    final location = TextEditingController(
      text: item?['location']?.toString() ?? '',
    );
    final price = TextEditingController(
      text: item?['rental_price']?.toString() ?? '',
    );
    final unit = TextEditingController(
      text: item?['price_unit']?.toString() ?? 'ڕۆژ',
    );
    final phone = TextEditingController(
      text: item?['phone']?.toString() ?? '',
    );

    XFile? selectedImage;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                backgroundColor: rentalDashCard,
                title: Text(
                  isEditing ? 'دەستکاریکردنی ئامێر' : 'زیادکردنی ئامێری نوێ',
                  style: const TextStyle(color: rentalDashGold),
                ),
                content: SizedBox(
                  width: 450,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: saving
                              ? null
                              : () async {
                                  await chooseImage((image) {
                                    dialogSetState(() {
                                      selectedImage = image;
                                    });
                                  });
                                },
                          child: Container(
                            width: double.infinity,
                            height: 170,
                            decoration: BoxDecoration(
                              color: rentalDashBlack,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: rentalDashGold,
                              ),
                            ),
                            child: selectedImage != null
                                ? FutureBuilder<Uint8List>(
                                    future: selectedImage!.readAsBytes(),
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData) {
                                        return ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.memory(
                                            snapshot.data!,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        );
                                      }

                                      return const Center(
                                        child: CircularProgressIndicator(
                                          color: rentalDashGold,
                                        ),
                                      );
                                    },
                                  )
                                : (item?['image_url'] != null &&
                                        item!['image_url']
                                            .toString()
                                            .isNotEmpty)
                                    ? ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        child: Image.network(
                                          item['image_url'],
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          errorBuilder:
                                              (context, error, stack) {
                                            return const Icon(
                                              Icons.broken_image,
                                              color: Colors.white54,
                                              size: 45,
                                            );
                                          },
                                        ),
                                      )
                                    : const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add_a_photo_outlined,
                                            color: rentalDashGold,
                                            size: 42,
                                          ),
                                          SizedBox(height: 10),
                                          Text(
                                            'کلیک بکە بۆ هەڵبژاردنی وێنە',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'وێنە: JPG / PNG / WEBP - تا 5MB',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 15),

                        field(name, 'ناوی ئامێر'),
                        field(type, 'جۆری ئامێر'),
                        field(description, 'وەسف'),
                        field(location, 'شوێن'),
                        field(
                          price,
                          'نرخ بە IQD',
                          keyboard: TextInputType.number,
                        ),
                        field(unit, 'یەکەی نرخ (ڕۆژ، کاتژمێر...)'),
                        field(
                          phone,
                          'ژمارەی مۆبایل',
                          keyboard: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('داخستن'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rentalDashGold,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            if (name.text.trim().isEmpty ||
                                location.text.trim().isEmpty ||
                                price.text.trim().isEmpty ||
                                phone.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'خانە پێویستەکان پڕ بکەرەوە',
                                  ),
                                ),
                              );
                              return;
                            }

                            final parsedPrice =
                                double.tryParse(price.text.trim());

                            if (parsedPrice == null || parsedPrice <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('نرخێکی دروست بنووسە'),
                                ),
                              );
                              return;
                            }

                            dialogSetState(() => saving = true);

                            try {
                              String imageUrl =
                                  item?['image_url']?.toString() ?? '';

                              if (selectedImage != null) {
                                imageUrl =
                                    await uploadImage(selectedImage!);
                              }

                              final values = {
                                'equipment_name': name.text.trim(),
                                'equipment_type': type.text.trim(),
                                'description': description.text.trim(),
                                'location': location.text.trim(),
                                'rental_price': parsedPrice,
                                'price_unit': unit.text.trim().isEmpty
                                    ? 'ڕۆژ'
                                    : unit.text.trim(),
                                'phone': phone.text.trim(),
                                'image_url': imageUrl,
                              };

                              if (isEditing) {
                                await supabase
                                    .from('rental_listings')
                                    .update(values)
                                    .eq('id', item['id']);
                              } else {
                                await supabase
                                    .from('rental_listings')
                                    .insert({
                                  ...values,
                                  'provider_id': provider!['id'],
                                  'is_active': true,
                                });
                              }

                              if (!mounted) return;

                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing
                                        ? 'گۆڕانکارییەکان پاشەکەوت کران'
                                        : 'ئامێرەکە زیاد کرا و بڵاوکرایەوە',
                                  ),
                                ),
                              );

                              await loadDashboard();
                            } catch (e) {
                              dialogSetState(() => saving = false);

                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('هەڵە: $e'),
                                ),
                              );
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Text(isEditing ? 'پاشەکەوتکردن' : 'بڵاوکردنەوە'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    name.dispose();
    type.dispose();
    description.dispose();
    location.dispose();
    price.dispose();
    unit.dispose();
    phone.dispose();
  }

  Widget field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: rentalDashBlack,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Future<void> toggleListing(
    String id,
    bool currentStatus,
  ) async {
    try {
      await supabase
          .from('rental_listings')
          .update({'is_active': !currentStatus})
          .eq('id', id);

      await loadDashboard();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('هەڵە: $e')),
      );
    }
  }

  Future<void> deleteListing(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: rentalDashCard,
          title: const Text(
            'سڕینەوەی ئامێر',
            style: TextStyle(color: rentalDashGold),
          ),
          content: const Text(
            'دڵنیایت دەتەوێت ئەم ئامێرە بسڕیتەوە؟',
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('نەخێر'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'بەڵێ، بیسڕەوە',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;

    try {
      await supabase
          .from('rental_listings')
          .delete()
          .eq('id', id);

      await loadDashboard();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('هەڵە: $e')),
      );
    }
  }

  Widget buildListingCard(Map<String, dynamic> item) {
    final active = item['is_active'] == true;
    final imageUrl = item['image_url']?.toString() ?? '';

    return Card(
      color: rentalDashCard,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          width: 85,
                          height: 85,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return imagePlaceholder();
                          },
                        )
                      : imagePlaceholder(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['equipment_name']?.toString() ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${item['rental_price']} IQD / ${item['price_unit']}',
                        style: const TextStyle(
                          color: rentalDashGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        active ? 'بڵاوکراوەتەوە' : 'ناچالاکە',
                        style: TextStyle(
                          color: active
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white12),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      showListingDialog(item: item);
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                    ),
                    label: const Text('دەستکاری'),
                    style: TextButton.styleFrom(
                      foregroundColor: rentalDashGold,
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      toggleListing(
                        item['id'].toString(),
                        active,
                      );
                    },
                    icon: Icon(
                      active ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                    ),
                    label: Text(active ? 'ناچالاککردن' : 'چالاککردن'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    deleteListing(item['id'].toString());
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget imagePlaceholder() {
    return Container(
      width: 85,
      height: 85,
      color: rentalDashBlack,
      child: const Icon(
        Icons.construction,
        color: rentalDashGold,
        size: 35,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: rentalDashBlack,
        appBar: AppBar(
          backgroundColor: rentalDashBlack,
          foregroundColor: rentalDashGold,
          title: const Text('بەڕێوەبردنی ئامێرەکان'),
          actions: [
            IconButton(
              onPressed: loadDashboard,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        floatingActionButton: provider != null
            ? FloatingActionButton.extended(
                onPressed: saving ? null : () => showListingDialog(),
                backgroundColor: rentalDashGold,
                foregroundColor: Colors.black,
                icon: const Icon(Icons.add),
                label: const Text('زیادکردنی ئامێر'),
              )
            : null,
        body: loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: rentalDashGold,
                ),
              )
            : provider == null
                ? const Center(
                    child: Text(
                      'زانیاری هەژمارەکەت نەدۆزرایەوە',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                : Column(
                    children: [
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: rentalDashCard,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider!['full_name'] ?? 'خاوەنی ئامێر',
                              style: const TextStyle(
                                color: rentalDashGold,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'دۆخی هەژمار: پەسەندکراو',
                              style: TextStyle(
                                color: Colors.greenAccent,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'کۆی ئامێرەکان: ${listings.length}',
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: listings.isEmpty
                            ? const Center(
                                child: Text(
                                  'هێشتا هیچ ئامێرێکت زیاد نەکردووە',
                                  style: TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  0,
                                  14,
                                  90,
                                ),
                                itemCount: listings.length,
                                itemBuilder: (context, index) {
                                  return buildListingCard(
                                    listings[index],
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
