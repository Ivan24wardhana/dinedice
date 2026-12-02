import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  // 60% Warna Dominan (Latar Belakang & Permukaan)
  static const Color backgroundSurface = Color(0xFFF8FAFC);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // 30% Warna Sekunder (Teks & Struktur)
  static const Color deepNavy = Color(0xFF0F172A);
  static const Color mutedSlate = Color(0xFF64748B);

  // 10% Warna Aksen Utama (Royal Blue Solid Tanpa Gradient)
  static const Color primaryBlue = Color(0xFF1D4ED8);
  static const Color secondaryBlue = Color(0xFF2563EB);

  // Variasi Opacity dari Warna Dasar Biru untuk Konsistensi Visual
  static const Color blueOpacity8 = Color.fromRGBO(29, 78, 216, 0.08);
  static const Color blueOpacity18 = Color.fromRGBO(29, 78, 216, 0.18);
  static const Color whiteOpacity15 = Color.fromRGBO(255, 255, 255, 0.15);

  // Satu-satunya Gradient Khusus untuk Kartu Hasil Pemenang Gacha
  static const LinearGradient winnerCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, secondaryBlue],
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundSurface,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        onPrimary: pureWhite,
        secondary: secondaryBlue,
        surface: pureWhite,
        onSurface: deepNavy,
        outline: blueOpacity18,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: pureWhite,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pureWhite,
        indicatorColor: blueOpacity8,
        elevation: 3,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: primaryBlue,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: mutedSlate,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primaryBlue, size: 24);
          }
          return const IconThemeData(color: mutedSlate, size: 24);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: pureWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
