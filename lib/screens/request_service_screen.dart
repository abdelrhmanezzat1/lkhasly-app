import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart'; // استدعاء الثيم

class RequestServiceScreen extends StatefulWidget {
  final String serviceTitle;
  const RequestServiceScreen({super.key, required this.serviceTitle});

  @override
  State<RequestServiceScreen> createState() => _RequestServiceScreenState();
}

class _RequestServiceScreenState extends State<RequestServiceScreen> {
  String _locationMessage = "اضغط على الزر لتحديد موقعك الحالي";
  bool _isLocating = false;
  bool _isSubmitting = false;

  // لحفظ الإحداثيات بمجرد الحصول عليها
  double? _latitude;
  double? _longitude;

  final supabase = Supabase.instance.client;

  // دالة طلب الصلاحيات وجلب إحداثيات الموقع الحالي
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLocating = true;
    });

    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationMessage = 'خدمات الموقع (GPS) مغلقة في جهازك يا غالي.';
        _isLocating = false;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationMessage = 'تم رفض صلاحية الوصول للموقع.';
          _isLocating = false;
        });
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationMessage = "تم تحديد موقعك بنجاح وسنقوم بتقديمه للفنيين.";
      });

    } catch (e) {
      setState(() {
        _locationMessage = "حدث خطأ أثناء جلب الموقع: $e";
      });
    } finally {
      setState(() {
        _isLocating = false;
      });
    }
  }

  // دالة إرسال الطلب لـ Supabase وإتمامه
  Future<void> _submitOrderToTechnicians() async {
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('برجاء تحديد موقعك الحالي أولاً يا غالي!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        throw Exception("يجب تسجيل الدخول أولاً يا غالي!");
      }

      // رفع الطلب إلى Supabase
      await supabase.from('orders').insert({
        'user_id': user.id,
        'latitude': _latitude,
        'longitude': _longitude,
        'service_type': widget.serviceTitle,
        'status': 'pending_technician',
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرسال طلبك بنجاح! جاري البحث عن فني متوفر...'),
            backgroundColor: AppTheme.accentColor,
          ),
        );
        // الرجوع للخلف أو الانتقال لصفحة الطلبات
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء تقديم الطلب: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Image.asset(
          'assets/logo.png', // اللوجو المرفق في الـ Assets
          height: 55,
          fit: BoxFit.contain,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            // أيقونة اللوكيشن المعدنية الرمادية المتناسقة مع التصميم الجديد
            const Icon(
              Icons.location_on,
              size: 100,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 10),
            Text(
              'طلب ${widget.serviceTitle}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 20),
            // كارت عرض حالة الموقع بتصميم معدني
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
              ),
              child: Text(
                _locationMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppTheme.textColor,
                  height: 1.5,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            const Spacer(),
            // زر تحديد الموقع الحالي
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1E1E), Color(0xFF121212)],
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: _isLocating ? null : _getCurrentLocation,
                icon: _isLocating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.my_location, color: Colors.white),
                label: Text(
                  _isLocating ? 'جاري التحديد...' : 'تحديد موقعي الحالي الأقرب للفني',
                  style: const TextStyle(color: Colors.white, fontFamily: 'Cairo', fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
              ),
            ),
            const SizedBox(height: 15),
            // زر "إتمام الطلب للفنيين" المضاف حديثاً
            _isSubmitting
                ? const Center(child: CircularProgressIndicator(color: AppTheme.accentColor))
                : ElevatedButton(
                    onPressed: _submitOrderToTechnicians,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor, // اللون المضيء للزر الأساسي
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'إتمام الطلب وعرضه على الفنيين 🚀',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}