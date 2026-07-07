import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'spare_parts_screen.dart'; 
import 'request_service_screen.dart'; // استدعاء شاشة طلب الخدمة وتحديد الموقع

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // دالة تسجيل الخروج للعودة لصفحة الدخول
  Future<void> _signOut(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // جلب بريد المستخدم الحالي من السيرفر
    final userEmail = Supabase.instance.client.auth.currentUser?.email ?? 'المستخدم';

    return Scaffold(
      appBar: AppBar(
        title: const Text('خدمات السيارات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => _signOut(context),
          )
        ],
      ),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مرحباً بك، \n$userEmail',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const Text(
              'اختر الخدمة المطلوبة:',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            // عرض الخدمات في شبكة أنيقة متصلة بالصفحات الجديدة
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildServiceCard(Icons.build, 'ميكانيكي سيارات', Colors.orange, () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const RequestServiceScreen(serviceTitle: 'ميكانيكي سيارات'))
                    );
                  }),
                  _buildServiceCard(Icons.electric_car, 'كهربائي سيارات', Colors.blue, () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const RequestServiceScreen(serviceTitle: 'كهربائي سيارات'))
                    );
                  }),
                 
                  _buildServiceCard(Icons.settings_applications, 'قطع غيار', Colors.green, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SparePartsScreen()),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ودجت مخصصة لبناء كارت الخدمة
  Widget _buildServiceCard(IconData icon, String title, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}