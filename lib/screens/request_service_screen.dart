import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'views/map_screen.dart';
class RequestServiceScreen extends StatefulWidget {
  final String serviceTitle;
  const RequestServiceScreen({super.key, required this.serviceTitle});

  @override
  State<RequestServiceScreen> createState() => _RequestServiceScreenState();
}

class _RequestServiceScreenState extends State<RequestServiceScreen> {
  String _locationMessage = "اضغط على الزر لتحديد موقعك الحالي";
  bool _isLocating = false;

  // دالة احترافية لطلب الصلاحيات وجلب إحداثيات الموقع الحالي
  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLocating = true;
    });

    bool serviceEnabled;
    LocationPermission permission;

    // 1. التحقق من تفعيل خدمة الموقع في الجهاز
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationMessage = 'خدمات الموقع (GPS) مغلقة في جهازك.';
        _isLocating = false;
      });
      return;
    }

    // 2. التحقق من صلاحيات التطبيق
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

    // 3. جلب الموقع الفعلي بعد الموافقة
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      setState(() {
        _locationMessage = "تم تحديد موقعك بنجاح:\nخط العرض: ${position.latitude}\nخط الطول: ${position.longitude}";
      });

      // 🔥 السحر هنا: بمجرد جلب الإحداثيات بنجاح، ننتقل فوراً لشاشة الخريطة
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const OsmMapSample(),
          ),
        );
      }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('طلب ${widget.serviceTitle}')),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.location_on, size: 80, color: Colors.redAccent[200]),
            const SizedBox(height: 24),
            Text(
              _locationMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.5),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _isLocating ? null : _getCurrentLocation,
              icon: _isLocating 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.my_location, color: Colors.white),
              label: Text(_isLocating ? 'جاري التحديد...' : 'تحديد موقعي الحالي الأقرب للفني', style: const TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}