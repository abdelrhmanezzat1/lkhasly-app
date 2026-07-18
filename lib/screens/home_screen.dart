import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'spare_parts_screen.dart'; 
import 'request_service_screen.dart'; 
import 'inspection_services_screen.dart'; 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = Supabase.instance.client.auth.currentUser?.email ?? 'المستخدم';

    // الألوان المستوحاة من لوجو "لخصلي" الفضي
    const Color bgDark = Color(0xFF12161A); // فضي داكن جداً (خلفية)
    const Color silverLight = Color(0xFFE2E8F0); // فضي فاتح
    const Color silverMedium = Color(0xFF94A3B8); // فضي متوسط
    const Color cardBg = Color(0xFF1E252B); // فضي متوسط مائل للرمادي الداكن للكروت

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        title: Row(
          children: [
            // 🌟 عرض لوجو التطبيق صغير في الـ AppBar 🌟
            Image.asset(
              'assets/logo.png',
              height: 35,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.directions_car, color: silverLight);
              },
            ),
            const SizedBox(width: 10),
            const Text(
              'خدمات السيارات',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => _signOut(context),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مرحباً بك، \n$userEmail',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: silverLight),
            ),
            const SizedBox(height: 24),
            const Text(
              'اختر الخدمة المطلوبة:',
              style: TextStyle(fontSize: 16, color: silverMedium),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildServiceCard(Icons.build, 'ميكانيكي سيارات', silverLight, cardBg, () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const RequestServiceScreen(serviceTitle: 'ميكانيكي سيارات'))
                    );
                  }),
                  _buildServiceCard(Icons.electric_car, 'كهربائي سيارات', silverLight, cardBg, () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const RequestServiceScreen(serviceTitle: 'كهربائي سيارات'))
                    );
                  }),
                  _buildServiceCard(Icons.find_in_page_sharp, 'طلب كشف وفحص', silverLight, cardBg, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const InspectionServicesScreen()),
                    );
                  }),
                  _buildServiceCard(Icons.settings_applications, 'قطع غيار', silverLight, cardBg, () {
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

  Widget _buildServiceCard(IconData icon, String title, Color accentColor, Color backgroundColor, VoidCallback onTap) {
    return Card(
      color: backgroundColor,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accentColor.withOpacity(0.3), width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: accentColor),
            const SizedBox(height: 12),
            Text(
              title, 
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}