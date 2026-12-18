/// تنسيق الأرقام والتواريخ بالعربية من غير مكتبات خارجية.

const List<String> arabicMonths = [
  "يناير",
  "فبراير",
  "مارس",
  "أبريل",
  "مايو",
  "يونيو",
  "يوليو",
  "أغسطس",
  "سبتمبر",
  "أكتوبر",
  "نوفمبر",
  "ديسمبر",
];

/// 12345.5 -> "12,346" (تقريب لأقرب جنيه، مع فواصل آلاف)
String formatMoney(num value) {
  final rounded = value.round();
  final negative = rounded < 0;
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(",");
    buffer.write(digits[i]);
  }
  return "${negative ? '-' : ''}$buffer";
}

/// يعزل الرقم باتجاه LTR عشان ما يتقلبش ترتيبه جوه نص عربي RTL.
String ltrNum(String text) => "\u2066$text\u2069";

String formatMoneyWithCurrency(num value) =>
    "${ltrNum(formatMoney(value))} ج.م";

/// زوج مبالغ (المصروف / الميزانية) بترتيب ثابت ما يتقلبش في RTL:
/// formatMoneyPair(0, 5000) -> "0 / 5,000" (المصروف الأول دايمًا).
String formatMoneyPair(num first, num second) =>
    ltrNum("${formatMoney(first)} / ${formatMoney(second)}");

/// "5 ديسمبر 2026"
String formatDate(DateTime date) =>
    "${date.day} ${arabicMonths[date.month - 1]} ${date.year}";

/// "ديسمبر 2026"
String formatMonth(DateTime date) =>
    "${arabicMonths[date.month - 1]} ${date.year}";

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

/// نسبة مئوية كنص: 0.456 -> "46%"
String formatPercent(double ratio) =>
    "${(ratio.clamp(0.0, 9.99) * 100).round()}%";
