import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final supabase = Supabase.instance.client;
  bool _isLoading = true;
  Map<String, dynamic>? userData;
  List<dynamic> userCars = [];
  List<dynamic> userOrders = [];

  @override
  void initState() {
    super.initState();
    fetchProfileData();
  }

  Future<void> fetchProfileData() async {
    setState(() { _isLoading = true; });
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        // 1. جلب بيانات المستخدم
        final profileRes = await supabase.from('profiles').select().eq('id', user.id).single();
        userData = profileRes;

        // 2. جلب سيارات المستخدم
        final carsRes = await supabase.from('cars').select().eq('user_id', user.id);
        userCars = carsRes;

        // 3. جلب طلبات المستخدم
        final ordersRes = await supabase.from('orders').select().eq('user_id', user.id).order('created_at', ascending: false);
        userOrders = ordersRes;
      }
    } catch (e) {
      print("Error fetching profile: $e");
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  // نافذة منبثقة لإضافة سيارة جديدة لـ Supabase
  void showAddCarDialog() {
    final nameController = TextEditingController();
    final modelController = TextEditingController();
    final plateController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161616),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFF2C2D30))),
        title: const Text("إضافة سيارة جديدة 🚗", style: TextStyle(color: Colors.white, fontFamily: 'Cairo'), textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            textFieldHelper("ماركة السيارة (مثال: تويوتا)", nameController),
            const SizedBox(height: 10),
            textFieldHelper("الموديل والسنة (مثال: كورولا 2023)", modelController),
            const SizedBox(height: 10),
            textFieldHelper("رقم اللوحة", plateController),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء", style: TextStyle(color: Colors.grey, fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF76B900)),
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final user = supabase.auth.currentUser;
                await supabase.from('cars').insert({
                  'user_id': user!.id,
                  'car_brand': nameController.text,
                  'car_model': modelController.text,
                  'plate_number': plateController.text,
                });
                Navigator.pop(context);
                fetchProfileData(); // إعادة تحميل البيانات
              }
            },
            child: const Text("حفظ", style: TextStyle(color: Colors.black, fontFamily: 'Cairo')),
          )
        ],
      ),
    );
  }

  Widget textFieldHelper(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFF0A0A0A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2C2D30))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("الملف الشخصي", style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF76B900)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // كارد بيانات المستخدم المعدني
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161616),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFF2C2D30)),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 35,
                          backgroundColor: Color(0xFF8E9094),
                          child: Icon(Icons.person, size: 40, color: Colors.black),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(userData?['full_name'] ?? 'اسم العميل', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                            Text(userData?['phone_number'] ?? 'رقم الهاتف غير مسجل', style: const TextStyle(color: Colors.grey, fontSize: 14, fontFamily: 'Cairo')),
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // قسم الجراج والسيارات
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("جراج السيارات الخاص بي 🔑", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Color(0xFF76B900), size: 30),
                        onPressed: showAddCarDialog,
                      )
                    ],
                  ),
                  const SizedBox(height: 10),
                  userCars.isEmpty
                      ? const Text("لا يوجد سيارات مضافة بعد.", style: TextStyle(color: Colors.grey, fontFamily: 'Cairo'))
                      : SizedBox(
                          height: 110,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: userCars.length,
                            itemBuilder: (context, index) {
                              final car = userCars[index];
                              return Container(
                                width: 180,
                                margin: const EdgeInsets.only(left: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF161616),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF2C2D30)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.directions_car, color: Color(0xFF8E9094), size: 30),
                                    const SizedBox(height: 5),
                                    Text(car['car_brand'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                                    Text(car['car_model'] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12, fontFamily: 'Cairo')),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                  const SizedBox(height: 25),

                  // سجل الطلبات
                  const Text("طلباتي السابقة 📋", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                  const SizedBox(height: 10),
                  userOrders.isEmpty
                      ? const Text("لا يوجد طلبات سابقة.", style: TextStyle(color: Colors.grey, fontFamily: 'Cairo'))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: userOrders.length,
                          itemBuilder: (context, index) {
                            final order = userOrders[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: const Color(0xFF161616),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF2C2D30)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("طلب رقم #${order['id']}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
                                      Text("الحالة: ${order['status']}", style: const TextStyle(color: Color(0xFF76B900), fontSize: 12, fontFamily: 'Cairo')),
                                    ],
                                  ),
                                  const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}