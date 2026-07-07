import 'package:flutter/material.dart';

class SparePartsScreen extends StatefulWidget {
  const SparePartsScreen({super.key});

  @override
  State<SparePartsScreen> createState() => _SparePartsScreenState();
}

class _SparePartsScreenState extends State<SparePartsScreen> {
  // قائمة تجريبية لقطع الغيار لعرضها في التطبيق
  final List<Map<String, dynamic>> _parts = [
    {'name': 'تيل فرامل أمامي', 'car': 'تويوتا كورولا', 'price': '850 ج.م', 'icon': Icons.disc_full},
    {'name': 'فيلتر زيت محرك', 'car': 'هيونداي إلنترا', 'price': '250 ج.م', 'icon': Icons.opacity},
    {'name': 'مساعدين خلفي (طقم)', 'car': 'ميتسوبيشي لانسر', 'price': '3200 ج.م', 'icon': Icons.construction},
    {'name': 'شمعات إشعال (بوجيهات)', 'car': 'نيسان صني', 'price': '450 ج.م', 'icon': Icons.flash_on},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('متجر قطع الغيار'),
      ),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // شريط البحث
            TextField(
              decoration: InputDecoration(
                hintText: 'ابحث عن قطعة غيار أو موديل سيارة...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            // قائمة قطع الغيار
            Expanded(
              child: ListView.builder(
                itemCount: _parts.length,
                itemBuilder: (context, index) {
                  final part = _parts[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green[50],
                        child: Icon(part['icon'], color: Colors.green),
                      ),
                      title: Text(part['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(part['car']),
                      trailing: Text(
                        part['price'],
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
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