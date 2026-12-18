import "package:flutter/material.dart";

/// هوية مصاريفي: أخضر مزرق (teal) هادي يوحي بالفلوس والنمو.
class AppTheme {
  static const Color seed = Color(0xFF0E7C6B);

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

/// ألوان التصنيفات في الرسوم والقوائم.
const Map<String, Color> categoryColors = {
  "أكل وشرب": Color(0xFFEF6C00),
  "مواصلات": Color(0xFF1565C0),
  "سكن وفواتير": Color(0xFF6A1B9A),
  "تسوق": Color(0xFFAD1457),
  "صحة": Color(0xFFC62828),
  "ترفيه": Color(0xFF00838F),
  "تعليم": Color(0xFF2E7D32),
  "مرتب": Color(0xFF0E7C6B),
  "شغل حر": Color(0xFF43A047),
  "مكافأة": Color(0xFF7CB342),
  "أخرى": Color(0xFF757575),
};

Color colorForCategory(String category) =>
    categoryColors[category] ?? const Color(0xFF757575);

IconData iconForCategory(String category) {
  switch (category) {
    case "أكل وشرب":
      return Icons.restaurant;
    case "مواصلات":
      return Icons.directions_car;
    case "سكن وفواتير":
      return Icons.home;
    case "تسوق":
      return Icons.shopping_bag;
    case "صحة":
      return Icons.medical_services;
    case "ترفيه":
      return Icons.movie;
    case "تعليم":
      return Icons.school;
    case "مرتب":
      return Icons.payments;
    case "شغل حر":
      return Icons.laptop_mac;
    case "مكافأة":
      return Icons.card_giftcard;
    default:
      return Icons.category;
  }
}
