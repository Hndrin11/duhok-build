
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'supplier_dashboard_page.dart';

class SupplierLoginPage extends StatefulWidget {
  final String language;

  const SupplierLoginPage({
    super.key,
    required this.language,
  });

  @override
  State<SupplierLoginPage> createState() => _SupplierLoginPageState();
}

class _SupplierLoginPageState extends State<SupplierLoginPage> {
  final supabase = Supabase.instance.client;

  final companyController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isRegistering = false;
  bool isLoading = false;
  bool hidePassword = true;

  String getText(String ku, String ar, String en) {
    if (widget.language == 'ar') return ar;
    if (widget.language == 'en') return en;
    return ku;
  }

  @override
  void dispose() {
    companyController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> sendWhatsAppRequest(String companyName) async {
    const phone = '9647505587863';

    final message = Uri.encodeComponent(
      'Hello, I registered my company on Duhok Build.\n'
      'Company name: $companyName\n'
      'Please review and activate my company account.',
    );

    final url = Uri.parse('https://wa.me/$phone?text=$message');

    try {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      showMessage(
        getText(
          'نەتوانرا WhatsApp بکرێتەوە',
          'تعذر فتح واتساب',
          'Could not open WhatsApp',
        ),
      );
    }
  }

  Future<void> register() async {
    final companyName = companyController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (companyName.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      showMessage(
        getText(
          'تکایە هەموو خانەکان پڕ بکەرەوە',
          'يرجى ملء جميع الحقول',
          'Please fill in all fields',
        ),
      );
      return;
    }

    if (password.length < 6) {
      showMessage(
        getText(
          'وشەی نهێنی دەبێت لانیکەم ٦ پیت بێت',
          'يجب أن تكون كلمة المرور 6 أحرف على الأقل',
          'Password must be at least 6 characters',
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'company_name': companyName,
          'phone': phone,
          'area': '',
        },
      );

      if (!mounted) return;

      showMessage(
        getText(
          'داواکاری تۆمارکردنت نێردرا. چاوەڕێی چالاککردنی ئەکاونتەکەت بە.',
          'تم إرسال طلب التسجيل. يرجى انتظار تفعيل حسابك.',
          'Registration submitted. Please wait for account activation.',
        ),
      );

      await sendWhatsAppRequest(companyName);
    } on AuthException catch (error) {
      showMessage(error.message);
    } catch (error) {
      showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage(
        getText(
          'ئیمەیڵ و وشەی نهێنی بنووسە',
          'أدخل البريد الإلكتروني وكلمة المرور',
          'Enter your email and password',
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user == null) {
        throw Exception('User not found');
      }

      final company = await supabase
          .from('companies')
          .select('id, name, is_active')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (company == null) {
        await supabase.auth.signOut();

        showMessage(
          getText(
            'هیچ کۆمپانیایەک بۆ ئەم ئەکاونتە نەدۆزرایەوە',
            'لم يتم العثور على شركة لهذا الحساب',
            'No company was found for this account',
          ),
        );
        return;
      }

      if (company['is_active'] != true) {
        await supabase.auth.signOut();

        showMessage(
          getText(
            'ئەکاونتەکەت هێشتا چالاک نەکراوە. چاوەڕێی پەسەندکردن بە.',
            'حسابك لم يتم تفعيله بعد. يرجى انتظار الموافقة.',
            'Your account is not active yet. Please wait for approval.',
          ),
        );
        return;
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SupplierDashboardPage(
            language: widget.language,
            companyName: company['name'] as String,
            companyId: company['id'].toString(),
          ),
        ),
      );
    } on AuthException catch (error) {
      showMessage(error.message);
    } catch (error) {
      showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword && hidePassword,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() => hidePassword = !hidePassword);
                  },
                )
              : null,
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
            'چوونەژوورەوەی کۆمپانیا',
            'دخول الشركات',
            'Company Login',
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.business,
                  size: 75,
                  color: Colors.blue,
                ),
                const SizedBox(height: 16),
                Text(
                  getText(
                    'بەخێربێیت بۆ Duhok Build',
                    'مرحباً بك في Duhok Build',
                    'Welcome to Duhok Build',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 28),

                if (isRegistering) ...[
                  buildField(
                    label: getText(
                      'ناوی کۆمپانیا',
                      'اسم الشركة',
                      'Company name',
                    ),
                    controller: companyController,
                    icon: Icons.business,
                  ),
                  buildField(
                    label: getText(
                      'ژمارەی مۆبایل',
                      'رقم الهاتف',
                      'Phone number',
                    ),
                    controller: phoneController,
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                ],

                buildField(
                  label: getText(
                    'ئیمەیڵ',
                    'البريد الإلكتروني',
                    'Email',
                  ),
                  controller: emailController,
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),

                buildField(
                  label: getText(
                    'وشەی نهێنی',
                    'كلمة المرور',
                    'Password',
                  ),
                  controller: passwordController,
                  icon: Icons.lock,
                  isPassword: true,
                ),

                const SizedBox(height: 8),

                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : (isRegistering ? register : login),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Text(
                          isRegistering
                              ? getText(
                                  'تۆمارکردنی کۆمپانیا',
                                  'تسجيل الشركة',
                                  'Register Company',
                                )
                              : getText(
                                  'چوونەژوورەوە',
                                  'تسجيل الدخول',
                                  'Login',
                                ),
                        ),
                ),

                const SizedBox(height: 16),

                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          setState(() {
                            isRegistering = !isRegistering;
                          });
                        },
                  child: Text(
                    isRegistering
                        ? getText(
                            'ئەکاونتت هەیە؟ بچۆ ژوورەوە',
                            'لديك حساب؟ سجل الدخول',
                            'Already have an account? Login',
                          )
                        : getText(
                            'کۆمپانیاکەت تۆمار بکە',
                            'سجل شركتك',
                            'Register your company',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
