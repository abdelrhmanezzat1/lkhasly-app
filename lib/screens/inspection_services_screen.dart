import 'package:flutter/material.dart';

import 'request_service_screen.dart'; // لتوجيه العميل لطلب الخدمة وتحديد موقعه بعد اختيار الكشف

class InspectionServicesScreen extends StatefulWidget {
  const InspectionServicesScreen({super.key});

  @override
  State<InspectionServicesScreen> createState() => _InspectionServicesScreenState();
}

class _InspectionServicesScreenState extends State<InspectionServicesScreen> {
  // قائمة الكشوفات بالأسعار المحددة من قبلك
  final List<Map<String, dynamic>> _inspections = [
    {'name': 'كشف ميكانيكا', 'price': '200 ج.م', 'icon': Icons.construction},
    {'name': 'كشف كهربا', 'price': '200 ج.م', 'icon': Icons.bolt},
    {'name': 'كشف كمبيوتر', 'price': '400 ج.م', 'icon': Icons.computer},
    {'name': 'كشف فرامل', 'price': '200 ج.m', 'icon': Icons.disc_full},
    {'name': 'كشف الزيوت والسوائل', 'price': '200 ج.م', 'icon': Icons.opacity},
    {'name': 'كشف عام شامل', 'price': '500 ج.م', 'icon': Icons.analytics},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // خلفية داكنة متطابقة
      appBar: AppBar(
        title: const Text('خدمات الكشف والفحص'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'اختر نوع الكشف لتحديد الفني والموقع:',
              style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _inspections.length,
                itemBuilder: (context, index) {
                  final item = _inspections[index];
                  return Card(
                    color: const Color(0xFF1E1E1E), // خلفية تناسب الثيم
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.amber.withOpacity(0.3), width: 1),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: Colors.amber.withOpacity(0.1),
                        child: Icon(item['icon'], color: Colors.amber),
                      ),
                      title: Text(
                        item['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                      ),
                      subtitle: const Text(
                        'كشف فني متخصص في مكانك',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item['price'],
                            style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white30),
                        ],
                      ),
                      onTap: () {
                        // عند الضغط على الكشف، يتم الانتقال لصفحة تحديد الموقع والطلب
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RequestServiceScreen(
                              serviceTitle: '${item['name']} (${item['price']})',
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}