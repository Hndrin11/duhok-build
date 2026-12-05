
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'rental_provider_dashboard_page.dart';

const Color rentalAuthGold = Color(0xFFD6A84F);
const Color rentalAuthBlack = Color(0xFF171717);
const Color rentalAuthCard = Color(0xFF242424);

class RentalProviderAuthPage extends StatefulWidget {
  const RentalProviderAuthPage({super.key});

  @override
  State<RentalProviderAuthPage> createState() =>
      _RentalProviderAuthPageState();
}

class _RentalProviderAuthPageState
    extends State<RentalProviderAuthPage> {
  final supabase = Supabase.instance.client;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final locationController = TextEditingController();

  bool isRegister = true;
  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    locationController.dispose();
    super.dispose();
  }

  void showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> registerProvider() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        phoneController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty) {
      showMessage('تکایە هەموو خانەکان پڕ بکەرەوە', error: true);
      return;
    }

    if (passwordController.text.length < 6) {
      showMessage('وشەی نهێنی دەبێت لانیکەم ٦ پیت بێت', error: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text,
        data: {
          'full_name': nameController.text.trim(),
          'phone': phoneController.text.trim(),
          'location': locationController.text.trim(),
          'account_type': 'rental_provider',
        },
      );

      final user = response.user;
      if (user == null) {
        throw Exception('دروستکردنی هەژمار سەرکەوتوو نەبوو');
      }

      if (response.session != null) {
        await createProviderProfile(user.id);
      }

      if (!mounted) return;

      showMessage(
        response.session == null
            ? 'هەژمار دروست کرا. ئیمەیڵەکەت پشتڕاست بکەرەوە و پاشان بچۆ ژوورەوە.'
            : 'داواکاری تۆمارکردنت نێردرا. چاوەڕێی پەسەندکردنی بەڕێوەبەر بە.',
      );

      if (response.session != null) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showMessage('هەڵە: $e', error: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> createProviderProfile(String userId) async {
    final existing = await supabase
        .from('rental_providers')
        .select('id')
        .eq('auth_user_id', userId)
        .maybeSingle();

    if (existing != null) return;

    await supabase.from('rental_providers').insert({
      'auth_user_id': userId,
      'full_name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'location': locationController.text.trim(),
      'status': 'pending',
    });
  }

  Future<void> loginProvider() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('ئیمەیڵ و وشەی نهێنی بنووسە', error: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = response.user;
      if (user == null) throw Exception('چوونەژوورەوە سەرکەوتوو نەبوو');

      final provider = await supabase
          .from('rental_providers')
          .select()
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (provider == null) {
        final metadata = user.userMetadata ?? {};

        await supabase.from('rental_providers').insert({
          'auth_user_id': user.id,
          'full_name': metadata['full_name'] ?? '',
          'phone': metadata['phone'] ?? '',
          'location': metadata['location'] ?? '',
          'status': 'pending',
        });

        await supabase.auth.signOut();
        if (mounted) {
          showMessage('داواکارییەکەت نێردرا. چاوەڕێی پەسەندکردن بە.');
        }
        return;
      }

      final status = provider['status'];

      if (!mounted) return;

      if (status == 'approved') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const RentalProviderDashboardPage(),
          ),
        );
      } else {
        await supabase.auth.signOut();

        if (!mounted) return;

        if (status == 'pending') {
          showMessage('هەژمارەکەت هێشتا پەسەند نەکراوە.');
        } else if (status == 'rejected') {
          showMessage('داواکارییەکەت ڕەتکراوەتەوە.', error: true);
        } else if (status == 'suspended') {
          showMessage('هەژمارەکەت ناچالاک کراوە.', error: true);
        } else {
          showMessage('دۆخی هەژمارەکەت ناسراو نییە.', error: true);
        }
      }
    } catch (e) {
      if (mounted) showMessage('هەڵە: $e', error: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget inputField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool password = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: password && obscurePassword,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: rentalAuthGold),
          suffixIcon: password
              ? IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: rentalAuthGold,
                  ),
                  onPressed: () {
                    setState(() => obscurePassword = !obscurePassword);
                  },
                )
              : null,
          filled: true,
          fillColor: rentalAuthBlack,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: rentalAuthGold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: rentalAuthBlack,
        appBar: AppBar(
          backgroundColor: rentalAuthBlack,
          foregroundColor: rentalAuthGold,
          title: const Text('هەژماری خاوەنی ئامێر'),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: rentalAuthCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: rentalAuthGold.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.construction,
                    color: rentalAuthGold,
                    size: 65,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isRegister ? 'تۆمارکردنی خاوەنی ئامێر' : 'چوونەژوورەوە',
                    style: const TextStyle(
                      color: rentalAuthGold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),
                  if (isRegister) ...[
                    inputField(nameController, 'ناوی تەواو', Icons.person),
                    inputField(
                      phoneController,
                      'ژمارەی مۆبایل',
                      Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),
                    inputField(
                      locationController,
                      'شوێن',
                      Icons.location_on,
                    ),
                  ],
                  inputField(
                    emailController,
                    'ئیمەیڵ',
                    Icons.email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  inputField(
                    passwordController,
                    'وشەی نهێنی',
                    Icons.lock,
                    password: true,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: rentalAuthGold,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: isLoading
                          ? null
                          : (isRegister ? registerProvider : loginProvider),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : Text(
                              isRegister ? 'تۆمارکردن' : 'چوونەژوورەوە',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => setState(() => isRegister = !isRegister),
                    child: Text(
                      isRegister
                          ? 'پێشتر هەژمارت هەیە؟ بچۆ ژوورەوە'
                          : 'هەژمارت نییە؟ تۆمار بکە',
                      style: const TextStyle(color: rentalAuthGold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}