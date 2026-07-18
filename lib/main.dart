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
    // تعريف درجات السمة المعدنية الكرومية (Metallic Dark Chrome Theme)
    const Color backgroundColor = Color(0xFF0A0A0A);     // أسود داكن جداً للخلفية الأساسية
    const Color cardColor = Color(0xFF141416);           // رمادي معدني للبطاقات والأسطح
    const Color primaryChrome = Color(0xFF8E9094);       // رمادي كرومي فضي للحدود والأيقونات الأساسية
    const Color neonAccent = Color(0xFF76B900);          // أخضر مضيء جذاب للأزرار والتفاعلات الهامة
    const Color textLight = Color(0xFFE0E0E2);           // رمادي فاتح ناصع للنصوص لراحة العين

    return MaterialApp(
      title: 'lakhsly',
      debugShowCheckedModeBanner: false,
      
      // تفعيل الاتجاه من اليمين إلى اليسار للغة العربية بشكل افتراضي
      locale: const Locale('ar', 'EG'),
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      
      // تطبيق الثيم الكرومي المعدني الموحد على التطبيق بالكامل
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundColor,
        primaryColor: primaryChrome,
        
        colorScheme: const ColorScheme.dark(
          primary: neonAccent,
          secondary: primaryChrome,
          surface: cardColor,
        ),
        
        // فرض الخط العربي "Cairo" لتصميم احترافي ومنسق
        fontFamily: 'Cairo',

        // تخصيص الـ AppBar في كامل التطبيق ليتناسب مع الهوية الفخمة
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent, // شفاف لإبراز الخلفية الداكنة الفخمة
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white, 
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),

        // تخصيص الأزرار لتصبح باللون الأخضر المضيء بنص أسود عريض وتأثير مجسم
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: neonAccent,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(
              fontSize: 16, 
              fontWeight: FontWeight.bold, 
              fontFamily: 'Cairo',
            ),
            elevation: 4,
          ),
        ),

        // تخصيص حقول الإدخال (Inputs) لتصبح معدنية داكنة مع توهج أخضر عند التحديد
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColor,
          labelStyle: const TextStyle(color: Colors.white70, fontFamily: 'Cairo'),
          hintStyle: const TextStyle(color: Colors.white38, fontFamily: 'Cairo'),
          prefixIconColor: primaryChrome,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryChrome.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryChrome.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: neonAccent, width: 1.5),
          ),
        ),
        
        useMaterial3: true,
      ),
      
      home: const LoginScreen(),
    );
  }
}