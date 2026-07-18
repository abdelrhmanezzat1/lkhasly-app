import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_1/screens/add_car_screen.dart';
import 'package:flutter_application_1/screens/views/technician_orders_screen.dart';

Future<void> verifyOtpAndNavigate({
  required BuildContext context,
  required String phoneNumber,
  required String userEnteredOtp,
  required String generatedOtp, 
  required String firstName,
  required String lastName,
  required String userType, // Expected: 'client' or 'technician'
}) async {
  
  // Verify matching OTP tokens
  if (userEnteredOtp != generatedOtp) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Invalid OTP code. Please try again.")),
    );
    return;
  }

  try {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user != null) {
      // تم التحديث هنا إلى 'profiles' بالجمع ليتوافق تماماً مع جدول قاعدة البيانات الخاص بك
      await supabase.from('profiles').insert({
        'id': user.id,
        'first_name': firstName,
        'last_name': lastName,
        'phone': phoneNumber,
        'user_type': userType,
      });

      // Role-based navigation router
      if (userType == 'client') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AddCarScreen(userId: user.id)),
        );
      } else if (userType == 'technician') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const TechnicianOrdersScreen()),
        );
      }
    }
  } catch (e) {
    print("Database insert failure context: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("خطأ أثناء حفظ البيانات: $e")),
    );
  }
}