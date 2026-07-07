import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';

void main() async {
  // التأكد من تهيئة أدوات فلاتر قبل الاتصال بالسيرفر
  WidgetsFlutterBinding.ensureInitialized();

  // ربط التطبيق بقاعدة بيانات Supabase الخاصة بك
  await Supabase.initialize(
    url: 'https://uewkpfwrmmpklpleqltg.supabase.co',
    anonKey: 'sb_publishable_ga6Aa3lhKff72zFzTZxvpQ_hq0nOLBV',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'lakhsly',
      debugShowCheckedModeBanner: false,
      // تفعيل الاتجاه من اليمين إلى اليسار للغة العربية
      locale: const Locale('ar', 'EG'),
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}