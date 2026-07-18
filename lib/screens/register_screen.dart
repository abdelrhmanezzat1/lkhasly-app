import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_car_screen.dart';
import 'views/technician_orders_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _userType; // 'client' or 'technician'
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // دالة التسجيل المباشر وتخطي الـ OTP مؤقتاً
  Future<void> _registerUserDirectly() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_userType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'الرجاء اختيار نوع الحساب أولاً (عميل أو فني) يا غالي',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: Color(0xFF141416),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      // 1. إنشاء حساب المستخدم في Supabase Auth
      final authResponse = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = authResponse.user;

      if (user != null) {
        // 2. إدخال البيانات المخصصة مباشرة في جدول الـ profiles
        await supabase.from('profiles').insert({
          'id': user.id,
          'first_name': _firstNameController.text.trim(),
          'last_name': _lastNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'user_type': _userType,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إنشاء الحساب بنجاح! أهلاً بك', style: TextStyle(fontFamily: 'Cairo')),
              backgroundColor: Color(0xFF76B900),
            ),
          );
        }

        // 3. التوجيه المباشر بناءً على نوع الحساب
        if (mounted) {
          if (_userType == 'client') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => AddCarScreen(userId: user.id)),
            );
          } else if (_userType == 'technician') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const TechnicianOrdersScreen()),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء التسجيل: $e', style: const TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ثيم الألوان الكرومية الفخمة المتناسقة مع الـ main واللوجن
    const Color bgDark = Color(0xFF0A0A0A);        // أسود داكن جداً للخلفية
    const Color cardBg = Color(0xFF141416);        // رمادي معدني لحقول الإدخال والكروت
    const Color neonAccent = Color(0xFF76B900);    // أخضر مضيء وجذاب للتفاعلات الهامة
    const Color silverLight = Color(0xFFE0E0E2);   // فضي فاتح ناصع للنصوص
    const Color silverMedium = Color(0xFF8E9094);  // رمادي كرومي للحدود والأيقونات

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        title: const Text(
          'إنشاء حساب جديد', 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Cairo'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const Text(
                'أهلاً بك في لخصلي! يرجى ملء البيانات التالية:',
                style: TextStyle(color: silverLight, fontSize: 15, fontFamily: 'Cairo'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              
              // حقل الاسم الأول
              TextFormField(
                controller: _firstNameController,
                style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                decoration: InputDecoration(
                  labelText: 'الاسم الأول',
                  labelStyle: const TextStyle(color: silverMedium, fontFamily: 'Cairo'),
                  prefixIcon: const Icon(Icons.person, color: silverMedium),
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
                validator: (v) => v!.isEmpty ? 'الرجاء إدخال الاسم الأول' : null,
              ),
              const SizedBox(height: 16),

              // حقل اسم العائلة
              TextFormField(
                controller: _lastNameController,
                style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                decoration: InputDecoration(
                  labelText: 'اسم العائلة',
                  labelStyle: const TextStyle(color: silverMedium, fontFamily: 'Cairo'),
                  prefixIcon: const Icon(Icons.person_outline, color: silverMedium),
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
                validator: (v) => v!.isEmpty ? 'الرجاء إدخال اسم العائلة' : null,
              ),
              const SizedBox(height: 16),

              // حقل البريد الإلكتروني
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
                validator: (v) => (v == null || !v.contains('@')) ? 'أدخل بريد إلكتروني صحيح' : null,
              ),
              const SizedBox(height: 16),

              // حقل رقم الهاتف
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف',
                  labelStyle: const TextStyle(color: silverMedium, fontFamily: 'Cairo'),
                  prefixIcon: const Icon(Icons.phone, color: silverMedium),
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
                validator: (v) => v!.isEmpty ? 'الرجاء إدخال رقم الهاتف' : null,
              ),
              const SizedBox(height: 16),

              // حقل كلمة المرور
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
                validator: (v) => (v == null || v.length < 6) ? 'كلمة المرور يجب أن لا تقل عن 6 أحرف' : null,
              ),
              const SizedBox(height: 25),

              // اختيار نوع المستخدم
              const Text(
                'تسجيل الحساب كـ:',
                style: TextStyle(color: silverLight, fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Cairo'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('عميل', style: TextStyle(color: Colors.white, fontFamily: 'Cairo', fontSize: 14)),
                      value: 'client',
                      groupValue: _userType,
                      activeColor: neonAccent,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => setState(() => _userType = val),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('فني صيانة', style: TextStyle(color: Colors.white, fontFamily: 'Cairo', fontSize: 14)),
                      value: 'technician',
                      groupValue: _userType,
                      activeColor: neonAccent,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => setState(() => _userType = val),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // زر إتمام التسجيل الفوري بالأخضر المضيء والنص الداكن الفخم
              ElevatedButton(
                onPressed: _isLoading ? null : _registerUserDirectly,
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
                        'إنشاء الحساب ومتابعة',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}