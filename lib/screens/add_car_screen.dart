import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart'; // تأكد أن هذا هو المسار والاسم الصحيح لصفحة الخدمات لديك

class AddCarScreen extends StatefulWidget {
  final String userId; // استقبال معرف العميل القادم من صفحة التسجيل لربط السيارة به
  
  const AddCarScreen({super.key, required this.userId});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // متحكمات الحقول لإدخال بيانات السيارة
  final _carTypeController = TextEditingController();
  final _carModelController = TextEditingController();
  final _carYearController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _carTypeController.dispose();
    _carModelController.dispose();
    _carYearController.dispose();
    super.dispose();
  }

  // دالة حفظ بيانات السيارة في جدول Supabase والانتقال للخدمات
  Future<void> _saveCarAndNavigate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      // إدخال البيانات مباشرة في جدول 'cars' في Supabase
      await supabase.from('cars').insert({
        'user_id': widget.userId, // ربط السيارة بالعميل الذي سجل الآن
        'car_type': _carTypeController.text.trim(),
        'car_model': _carModelController.text.trim(),
        'car_year': int.parse(_carYearController.text.trim()), // تحويل السنة لرقم
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      // التوجه فوراً لصفحة الخدمات بعد الحفظ بنجاح وتخطي الشاشة السابقة
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()), 
      );
    } catch (e) {
      // إظهار رسالة خطأ في حال فشل الاتصال بقاعدة البيانات
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء حفظ بيانات السيارة: $e'), 
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إضافة بيانات السيارة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false, // منع العودة للخلف لضمان إدخال بيانات السيارة أولاً
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.grey[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // أيقونة سيارة ترحيبية في الأعلى
                const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 90,
                  color: Colors.blueAccent,
                ),
                const SizedBox(height: 16),
                
                const Text(
                  'مرحباً بك في لخصلي!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                const Text(
                  'رجاءً أدخل بيانات سيارتك لتسهيل وتخصيص عملية طلب الصيانة لاحقاً.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                ),
                const SizedBox(height: 32),

                // حقل إدخال نوع السيارة
                TextFormField(
                  controller: _carTypeController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: 'نوع السيارة (مثال: تويوتا، هيونداي)',
                    prefixIcon: const Icon(Icons.directions_car),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v!.isEmpty ? 'رجاءً حدد نوع السيارة' : null,
                ),
                const SizedBox(height: 16),

                // حقل إدخال موديل السيارة
                TextFormField(
                  controller: _carModelController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: 'موديل السيارة (مثال: كورولا، إلنترا)',
                    prefixIcon: const Icon(Icons.model_training),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v!.isEmpty ? 'رجاءً حدد موديل السيارة' : null,
                ),
                const SizedBox(height: 16),

                // حقل إدخال سنة الصنع
                TextFormField(
                  controller: _carYearController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'سنة الإصدار (مثال: 2022)',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    if (v!.isEmpty) return 'رجاءً أدخل سنة الإصدار';
                    if (int.tryParse(v) == null) return 'رجاءً أدخل سنة صحيحة';
                    return null;
                  },
                ),
                const SizedBox(height: 40),

                // زر الحفظ التفاعلي مع حالة التحميل
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveCarAndNavigate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green[600],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  child: _isLoading 
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          'حفظ والانتقال لصفحة الخدمات',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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