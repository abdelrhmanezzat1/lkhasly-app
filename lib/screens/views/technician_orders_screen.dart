import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TechnicianOrdersScreen extends StatefulWidget {
  const TechnicianOrdersScreen({Key? key}) : super(key: key);

  @override
  State<TechnicianOrdersScreen> createState() => _TechnicianOrdersScreenState();
}

class _TechnicianOrdersScreenState extends State<TechnicianOrdersScreen> {
  // الديناميكية القادمة من قاعدة البيانات لطلب العميل اللحظي
  String clientName = "Searching for requests...";
  String clientPhone = "01xxxxxxxxx";
  String carDetails = "No active requests nearby";
  
  // إحداثيات المواقع الجغرافية
  LatLng technicianLocation = const LatLng(30.1234, 31.2345); // موقع الفني الافتراضي (الـ GPS الحالي له)
  LatLng clientLocation = const LatLng(30.1234, 31.2345); 

  late GoogleMapController mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {}; 

  String distanceText = "0.0 KM";
  String durationText = "0 Mins";

  @override
  void initState() {
    super.initState();
    _initTechnicianMarker();
    _listenToIncomingOrders();
  }

  // وضع علامة موقع الفني المبدئية على الخريطة
  void _initTechnicianMarker() {
    _markers.add(
      Marker(
        markerId: const MarkerId('technician'),
        position: technicianLocation,
        infoWindow: const InfoWindow(title: "Your Location"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );
  }


  void _listenToIncomingOrders() {
    Supabase.instance.client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('status', 'pending')
        .listen((List<Map<String, dynamic>> activeOrders) {
      if (activeOrders.isNotEmpty) {
        // التقاط الطلب الأحدث المتاح في السيرفر
        final latestOrder = activeOrders.first;
        
        setState(() {
          carDetails = "${latestOrder['car_info'] ?? ''} - (${latestOrder['service_type'] ?? ''}: ${latestOrder['issue_description'] ?? ''})";
          clientLocation = LatLng(
            latestOrder['client_lat'].toDouble(),
            latestOrder['client_lng'].toDouble(),
          );
          clientName = "Client Order #${latestOrder['id']}"; 
        });

       
        _updateMarkersAndRoute();
      }
    });
  }


  void _updateMarkersAndRoute() {
    setState(() {
      _markers.clear();
      // إعادة إضافة موقع الفني
      _markers.add(
        Marker(
          markerId: const MarkerId('technician'),
          position: technicianLocation,
          infoWindow: const InfoWindow(title: "Your Location"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
      // إضافة موقع العميل المستلم ديناميكياً
      _markers.add(
        Marker(
          markerId: const MarkerId('client'),
          position: clientLocation,
          infoWindow: InfoWindow(title: clientName),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    });

    mapController.animateCamera(CameraUpdate.newLatLngZoom(clientLocation, 14.0));

    _getOSRMRouteDirections();
  }

  Future<void> _getOSRMRouteDirections() async {
    final String url = 
        "https://router.project-osrm.org/route/v1/driving/${technicianLocation.longitude},${technicianLocation.latitude};${clientLocation.longitude},${clientLocation.latitude}?overview=full&geometries=polyline";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['routes'].isNotEmpty) {
          final route = data['routes'][0];

          double distanceInMeters = route['distance'].toDouble();
          double durationInSeconds = route['duration'].toDouble();

          double distanceInKm = distanceInMeters / 1000;
          int durationInMins = (durationInSeconds / 60).round();

          setState(() {
            distanceText = "${distanceInKm.toStringAsFixed(1)} KM";
            durationText = "$durationInMins Mins";
          });

          final String overviewPolyline = route['geometry'];
          
          List<PointLatLng> result = PolylinePoints.decodePolyline(overviewPolyline);
          
          List<LatLng> polylineCoordinates = result
              .map((point) => LatLng(point.latitude, point.longitude))
              .toList();

          setState(() {
            _polylines.clear();
            _polylines.add(
              Polyline(
                polylineId: const PolylineId('free_osrm_route'),
                points: polylineCoordinates,
                color: Colors.blueAccent,
                width: 6,
              ),
            );
          });
        }
      }
    } catch (e) {
      print("OSRM API Realtime navigation processing fault: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Incoming Maintenance Requests"),
        backgroundColor: Colors.amber[700],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: technicianLocation,
              zoom: 14.0,
            ),
            onMapCreated: (controller) => mapController = controller,
            markers: _markers,
            polylines: _polylines,
          ),
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          clientName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.phone, color: Colors.green),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    Text("Phone: $clientPhone", style: const TextStyle(color: Colors.grey)),
                    const Divider(),
                    Text("Request & Car Details:\n$carDetails", style: const TextStyle(fontSize: 15)),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_car, color: Colors.amber),
                            const SizedBox(width: 5),
                            Text("Distance: $distanceText", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.access_time, color: Colors.amber),
                            const SizedBox(width: 5),
                            Text("Time: $durationText", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(double.infinity, 45),
                      ),
                      onPressed: () {},
                      child: const Text("Accept Request & Navigate", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}