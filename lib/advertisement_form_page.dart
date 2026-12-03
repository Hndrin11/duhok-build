
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdvertisementFormPage extends StatefulWidget {
  final String language;

  const AdvertisementFormPage({
    super.key,
    required this.language,
  });

  @override
  State<AdvertisementFormPage> createState() =>
      _AdvertisementFormPageState();
}

class _AdvertisementFormPageState
    extends State<AdvertisementFormPage> {
  final supabase = Supabase.instance.client;
  final ImagePicker picker = ImagePicker();

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController messageController =
      TextEditingController();

  Uint8List? imageBytes;
  String? imageName;

  bool loading = false;

  String getText(String ku, String ar, String en) {
    final lang = widget.language.toLowerCase();

    if (lang == 'ku' || lang == 'kurdish') {
      return ku;
    }

    if (lang == 'ar' || lang == 'arabic') {
      return ar;
    }

    return en;
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> pickAdvertisementImage() async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();

      if (!mounted) return;

      setState(() {
        imageBytes = bytes;
        imageName = pickedFile.name;
      });
    } catch (e) {
      showMessage('Could not select image: $e');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submitAdvertisement() async {
    if (titleController.text.trim().isEmpty ||
        messageController.text.trim().isEmpty) {
      showMessage(
        getText(
          'تکایە ناونیشان و پەیام پڕبکەرەوە',
          'يرجى إدخال العنوان والرسالة',
          'Please enter the title and message.',
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Please log in first.');
      }

      // Find the company belonging to the logged-in supplier.
      final companyData = await supabase
          .from('companies')
          .select('id')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (companyData == null) {
        throw Exception('No company found for this account.');
      }

      final String companyId = companyData['id'].toString();

      String? uploadedImageUrl;

      // Upload image to Supabase Storage if an image was selected.
      if (imageBytes != null && imageName != null) {
        final extension =
            imageName!.split('.').last.toLowerCase();

        String contentType;

        switch (extension) {
          case 'png':
            contentType = 'image/png';
            break;
          case 'webp':
            contentType = 'image/webp';
            break;
          case 'jpg':
          case 'jpeg':
            contentType = 'image/jpeg';
            break;
          default:
            throw Exception(
              'Please select a JPG, PNG or WEBP image.',
            );
        }

        final filePath =
            '${user.id}/${DateTime.now().millisecondsSinceEpoch}.$extension';

        await supabase.storage
            .from('advertisement-images')
            .uploadBinary(
              filePath,
              imageBytes!,
              fileOptions: FileOptions(
                contentType: contentType,
                upsert: false,
              ),
            );

        uploadedImageUrl = supabase.storage
            .from('advertisement-images')
            .getPublicUrl(filePath);
      }

      // Save advertisement request as pending.
      await supabase.from('advertisements').insert({
        'company_id': companyId,
        'title': titleController.text.trim(),
        'message': messageController.text.trim(),
        'image_url': uploadedImageUrl,
        'status': 'pending',
      });

      if (!mounted) return;

      showMessage(
        getText(
          'داواکاری ڕیکلامەکەت نێردرا بۆ بەڕێوەبەر',
          'تم إرسال طلب الإعلان إلى الإدارة',
          'Advertisement request submitted successfully!',
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      showMessage('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          getText(
            'ڕیکلام',
            'الإعلانات',
            'Advertising',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              getText(
                'داواکاری ڕیکلام',
                'طلب إعلان',
                'Create Advertisement',
              ),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: getText(
                  'ناونیشانی ڕیکلام',
                  'عنوان الإعلان',
                  'Advertisement Title',
                ),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.title),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: getText(
                  'پەیامی ڕیکلام',
                  'رسالة الإعلان',
                  'Advertisement Message',
                ),
                border: const OutlineInputBorder(),
                alignLabelWithHint: true,
                prefixIcon: const Icon(Icons.message),
              ),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed:
                  loading ? null : pickAdvertisementImage,
              icon: const Icon(Icons.image),
              label: Text(
                getText(
                  'هەڵبژاردنی وێنە',
                  'اختيار صورة',
                  'Choose Advertisement Image',
                ),
              ),
            ),

            const SizedBox(height: 12),

            if (imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  imageBytes!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            if (imageName != null) ...[
              const SizedBox(height: 8),
              Text(
                imageName!,
                textAlign: TextAlign.center,
              ),
              TextButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        setState(() {
                          imageBytes = null;
                          imageName = null;
                        });
                      },
                icon: const Icon(Icons.delete_outline),
                label: Text(
                  getText(
                    'سڕینەوەی وێنە',
                    'حذف الصورة',
                    'Remove Image',
                  ),
                ),
              ),
            ],

            const SizedBox(height: 25),

            ElevatedButton.icon(
              onPressed:
                  loading ? null : submitAdvertisement,
              icon: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send),
              label: Text(
                loading
                    ? getText(
                        'تکایە چاوەڕێ بکە...',
                        'يرجى الانتظار...',
                        'Please wait...',
                      )
                    : getText(
                        'ناردنی داواکاری',
                        'إرسال الطلب',
                        'Submit Advertisement',
                      ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              getText(
                'ڕیکلامەکەت دوای پەسەندکردنی Admin بڵاودەکرێتەوە.',
                'سيتم نشر إعلانك بعد موافقة المسؤول.',
                'Your advertisement will be published after admin approval.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
