
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CompanyProfilePage extends StatefulWidget {
  final String language;

  const CompanyProfilePage({
    super.key,
    required this.language,
  });

  @override
  State<CompanyProfilePage> createState() =>
      _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  final supabase = Supabase.instance.client;
  final picker = ImagePicker();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();

  String? companyId;
  String selectedArea = 'Duhok';

  String? logoUrl;
  String? coverUrl;

  List<Map<String, dynamic>> gallery = [];

  bool isLoading = true;
  bool isSaving = false;

  String getText(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please login again');
      }

      final company = await supabase
          .from('companies')
          .select()
          .eq('auth_user_id', user.id)
          .single();

      companyId = company['id'].toString();

      nameController.text = (company['name'] ?? '').toString();
      phoneController.text = (company['phone'] ?? '').toString();
      addressController.text =
          (company['address'] ?? '').toString();
      descriptionController.text =
          (company['description'] ?? '').toString();

      final area = (company['area'] ?? 'Duhok').toString();

      const areas = ['Duhok', 'Zakho', 'Semel', 'Other'];

      selectedArea = areas.contains(area) ? area : 'Other';

      logoUrl = company['logo_url']?.toString();
      coverUrl = company['cover_url']?.toString();

      final photos = await supabase
          .from('company_gallery')
          .select()
          .eq('company_id', companyId!)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        gallery = List<Map<String, dynamic>>.from(photos);
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<String?> uploadImage() async {
    try {
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1400,
      );

      if (file == null) return null;

      final bytes = await file.readAsBytes();

      final originalExtension =
          file.name.contains('.')
              ? file.name.split('.').last.toLowerCase()
              : 'jpg';

      final extension =
          ['jpg', 'jpeg', 'png', 'webp'].contains(originalExtension)
              ? originalExtension
              : 'jpg';

      final contentType = extension == 'png'
          ? 'image/png'
          : extension == 'webp'
              ? 'image/webp'
              : 'image/jpeg';

      final filePath =
          '$companyId/profile/${DateTime.now().microsecondsSinceEpoch}.$extension';

      await supabase.storage
          .from('product-images')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              contentType: contentType,
            ),
          );

      return supabase.storage
          .from('product-images')
          .getPublicUrl(filePath);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
      return null;
    }
  }

  Future<void> changeLogo() async {
    final url = await uploadImage();

    if (url == null || !mounted) return;

    setState(() => logoUrl = url);
  }

  Future<void> changeCover() async {
    final url = await uploadImage();

    if (url == null || !mounted) return;

    setState(() => coverUrl = url);
  }

  Future<void> addGalleryPhoto() async {
    final url = await uploadImage();

    if (url == null || companyId == null) return;

    try {
      await supabase.from('company_gallery').insert({
        'company_id': companyId,
        'image_url': url,
      });

      await loadGallery();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              getText(
                'وێنەکە زیاد کرا',
                'تمت إضافة الصورة',
                'Photo added',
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

  Future<void> loadGallery() async {
    if (companyId == null) return;

    final photos = await supabase
        .from('company_gallery')
        .select()
        .eq('company_id', companyId!)
        .order('created_at', ascending: false);

    if (!mounted) return;

    setState(() {
      gallery = List<Map<String, dynamic>>.from(photos);
    });
  }

  Future<void> deleteGalleryPhoto(
    Map<String, dynamic> photo,
  ) async {
    try {
      await supabase
          .from('company_gallery')
          .delete()
          .eq('id', photo['id']);

      await loadGallery();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  Future<void> saveProfile() async {
    if (companyId == null) return;

    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            getText(
              'تکایە ناوی کۆمپانیا بنووسە',
              'يرجى إدخال اسم الشركة',
              'Please enter company name',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      await supabase
          .from('companies')
          .update({
            'name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
            'area': selectedArea,
            'address': addressController.text.trim(),
            'description': descriptionController.text.trim(),
            'logo_url': logoUrl,
            'cover_url': coverUrl,
          })
          .eq('id', companyId!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            getText(
              'زانیارییەکان پاشەکەوت کران',
              'تم حفظ معلومات الشركة',
              'Company profile saved',
            ),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget imagePreview(String? url, double height) {
    if (url == null || url.isEmpty) {
      return Container(
        height: height,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: const Icon(
          Icons.add_photo_alternate_outlined,
          size: 45,
          color: Colors.grey,
        ),
      );
    }

    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          color: Colors.grey.shade200,
          child: const Icon(Icons.broken_image, size: 40),
        );
      },
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    int lines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: lines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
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
            'پرۆفایلی کۆمپانیا',
            'ملف الشركة',
            'Company Profile',
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle(
                    getText(
                      'وێنەی سەرەکی',
                      'صورة الغلاف',
                      'Cover Photo',
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: imagePreview(coverUrl, 170),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: changeCover,
                    icon: const Icon(Icons.photo_camera),
                    label: Text(
                      getText(
                        'گۆڕینی وێنەی سەرەکی',
                        'تغيير صورة الغلاف',
                        'Change cover photo',
                      ),
                    ),
                  ),

                  sectionTitle(
                    getText('لۆگۆی کۆمپانیا', 'شعار الشركة', 'Company Logo'),
                  ),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: SizedBox(
                          width: 95,
                          height: 95,
                          child: imagePreview(logoUrl, 95),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: changeLogo,
                          icon: const Icon(Icons.upload),
                          label: Text(
                            getText(
                              'زیادکردنی لۆگۆ',
                              'إضافة الشعار',
                              'Upload logo',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  sectionTitle(
                    getText(
                      'زانیارییەکانی کۆمپانیا',
                      'معلومات الشركة',
                      'Company Information',
                    ),
                  ),
                  inputField(
                    getText('ناوی کۆمپانیا', 'اسم الشركة', 'Company name'),
                    nameController,
                  ),
                  inputField(
                    getText('ژمارەی تەلەفۆن', 'رقم الهاتف', 'Phone number'),
                    phoneController,
                    keyboardType: TextInputType.phone,
                  ),

                  DropdownButtonFormField<String>(
                    value: selectedArea,
                    decoration: InputDecoration(
                      labelText: getText(
                        'شار / ناوچە',
                        'المدينة / المنطقة',
                        'City / Area',
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'Duhok',
                        child: Text(getText('دهۆک', 'دهوك', 'Duhok')),
                      ),
                      DropdownMenuItem(
                        value: 'Zakho',
                        child: Text(getText('زاخۆ', 'زاخو', 'Zakho')),
                      ),
                      DropdownMenuItem(
                        value: 'Semel',
                        child: Text(getText('سێمێل', 'سميل', 'Semel')),
                      ),
                      DropdownMenuItem(
                        value: 'Other',
                        child: Text(getText('شوێنێکی تر', 'أخرى', 'Other')),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedArea = value);
                      }
                    },
                  ),

                  const SizedBox(height: 14),

                  inputField(
                    getText(
                      'ناونیشانی تەواو',
                      'العنوان الكامل',
                      'Full address',
                    ),
                    addressController,
                    lines: 2,
                  ),

                  inputField(
                    getText(
                      'دەربارەی کۆمپانیا',
                      'نبذة عن الشركة',
                      'About the company',
                    ),
                    descriptionController,
                    lines: 4,
                  ),

                  sectionTitle(
                    getText(
                      'گەلەری وێنەکانی کۆمپانیا',
                      'معرض صور الشركة',
                      'Company Photo Gallery',
                    ),
                  ),

                  OutlinedButton.icon(
                    onPressed: addGalleryPhoto,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: Text(
                      getText(
                        'زیادکردنی وێنە',
                        'إضافة صورة',
                        'Add company photo',
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (gallery.isEmpty)
                    Text(
                      getText(
                        'هێشتا هیچ وێنەیەک زیاد نەکراوە',
                        'لم تتم إضافة صور بعد',
                        'No company photos added yet',
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: gallery.length,
                      itemBuilder: (context, index) {
                        final photo = gallery[index];

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                photo['image_url'],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.broken_image);
                                },
                              ),
                            ),
                            Positioned(
                              right: 5,
                              top: 5,
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () =>
                                      deleteGalleryPhoto(photo),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : saveProfile,
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        getText(
                          'پاشەکەوتکردنی زانیارییەکان',
                          'حفظ المعلومات',
                          'Save profile',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}
