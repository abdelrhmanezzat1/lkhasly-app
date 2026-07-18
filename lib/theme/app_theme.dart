import 'package:flutter/material.dart';

class AppTheme {
  // تعريف درجات الألوان المعدنية المظلمة
  static const Color backgroundColor = Color(0xFF0A0A0A); // أسود فخم جداً خلفية التطبيق
  static const Color cardColor = Color(0xFF141416);        // رمادي معدني داكن للبطاقات
  static const Color primaryColor = Color(0xFF8E9094);     // رمادي كرومي فضي أساسي للحدود والأيقونات
  static const Color accentColor = Color(0xFF76B900);      // اللون الأخضر المضيء المميز للتنبيهات والأزرار التفاعلية
  static const Color textColor = Color(0xFFE0E0E2);        // رمادي فاتح مريح للعين للنصوص

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      cardColor: cardColor,
      fontFamily: 'Cairo', // فرض الخط العربي المميز للتصميم بالكامل
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textColor, fontFamily: 'Cairo'),
        bodyMedium: TextStyle(color: textColor, fontFamily: 'Cairo'),
        titleMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}