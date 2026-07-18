import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'register_screen.dart'; 
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  Future<void> _signIn() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إدخال البريد الإلكتروني وكلمة المرور يا غالي'), 
          backgroundColor: Color(0xFF141416),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response.user != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تسجيل الدخول: $e'), 
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'io.supabase.lakhsly://login-callback',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تسجيل الدخول بـ Google: $e'), 
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // درجات الألوان المعدنية الفخمة المتناسقة مع الثيم الجديد واللوجو
    const Color bgDark = Color(0xFF0A0A0A);        // أسود داكن جداً خلفية الصفحة
    const Color cardBg = Color(0xFF141416);        // رمادي معدني للبطاقات وحقول الإدخال
    const Color neonAccent = Color(0xFF76B900);    // أخضر مضيء وجذاب للأزرار والتوهج
    const Color silverLight = Color(0xFFE0E0E2);   // فضي فاتح ناصع للنصوص والأيقونات الثانوية
    const Color silverMedium = Color(0xFF8E9094);  // رمادي كرومي للحدود والنصوص المساعدة

    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 🌟 عرض لوجو التطبيق الاحترافي الفخم في الأعلى 🌟
                Center(
                  child: Image.asset(
                    'assets/logo.png', // مسار اللوجو الجديد
                    height: 140,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // في حال عدم قراءة ملف assets حالياً كبديل مؤقت فخم
                      return Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: cardBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: silverMedium, width: 2),
                        ),
                        child: const Icon(Icons.directions_car, size: 70, color: silverLight),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'لخصلي - Lakhsly',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'سجل دخولك لتجربة صيانة سيارات أسرع وأسهل',
                  style: TextStyle(
                    fontSize: 14, 
                    color: silverMedium,
                    fontFamily: 'Cairo',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 35),

                // حقل البريد الإلكتروني (تصميم معدني متكامل)
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    labelStyle: const TextStyle(color: silverMedium, fontFamily: 'Cairo'),
                    prefixIcon: const Icon(Icons.email, color: silverMedium),
                    filled: true,
                    fillColor: cardBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: silverMedium.withOpacity(0.2)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: silverMedium.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: neonAccent, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // حقل كلمة المرور (تصميم معدني متكامل)
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور',
                    labelStyle: const TextStyle(color: silverMedium, fontFamily: 'Cairo'),
                    prefixIcon: const Icon(Icons.lock, color: silverMedium),
                    filled: true,
                    fillColor: cardBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: silverMedium.withOpacity(0.2)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: silverMedium.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: neonAccent, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // زر تسجيل الدخول الأساسي باللون الأخضر المضيء والنص الداكن الفخم
                ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: neonAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 5,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2.5),
                        )
                      : const Text(
                          'تسجيل الدخول', 
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Cairo'),
                        ),
                ),
                const SizedBox(height: 20),

                // فاصل بخطوط معدنية
                Row(
                  children: [
                    const Expanded(child: Divider(color: cardBg)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'أو سجل الدخول عبر', 
                        style: TextStyle(color: silverMedium, fontSize: 13, fontFamily: 'Cairo'),
                      ),
                    ),
                    const Expanded(child: Divider(color: cardBg)),
                  ],
                ),
                const SizedBox(height: 20),

                // زر تسجيل الدخول بواسطة Google المطور المتناسق مع الهوية الجديدة
                OutlinedButton(
                  onPressed: _isGoogleLoading ? null : _signInWithGoogle,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: silverMedium.withOpacity(0.3), width: 1.5),
                    backgroundColor: cardBg,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _isGoogleLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: silverLight, strokeWidth: 2),
                            )
                          : Image.network(
                              'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                              height: 24,
                              width: 24,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.g_mobiledata, color: Colors.white, size: 28);
                              },
                            ),
                      const SizedBox(width: 12),
                      const Flexible(
                        child: Text(
                          'تسجيل الدخول بواسطة Google',
                          style: TextStyle(
                            fontWeight: FontWeight.bold, 
                            fontSize: 15, 
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // رابط إنشاء حساب جديد
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    'ليس لديك حساب؟ سجل الآن مجاناً',
                    style: TextStyle(
                      color: neonAccent, 
                      fontSize: 15, 
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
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