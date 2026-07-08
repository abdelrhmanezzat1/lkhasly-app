import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class OsmMapSample extends StatelessWidget {
  const OsmMapSample({super.key});

  @override
  Widget build(BuildContext context) {
    // الإحداثيات الدقيقة الملتقطة من واجهة طلب الخدمة في تطبيقك
    const LatLng userLocation = LatLng(30.20002, 31.134901000000003);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'موقع طلب الصيانة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: userLocation, // فتح الخريطة مباشرة على موقع العميل
          initialZoom: 16.0,          // درجة تقريب مناسبة لرؤية تفاصيل الشوارع
        ),
        children: [
          // طبقة تحميل الخرائط مجاناً وبدون API Key من OpenStreetMap
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.lkhasly_app',
          ),
          
          // طبقة الدبوس (Marker) لتحديد مكان العميل بصرياً
          const MarkerLayer(
            markers: [
              Marker(
                point: userLocation,
                width: 80,
                height: 80,
                child: Icon(
                  Icons.location_on,
                  color: Colors.red, // الدبوس باللون الأحمر ليكون واضحاً للفني
                  size: 50,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}