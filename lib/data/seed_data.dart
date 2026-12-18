import "../models/savings_goal.dart";
import "../models/transaction_entry.dart";

/// تصنيفات المصروفات.
const List<String> expenseCategories = [
  "أكل وشرب",
  "مواصلات",
  "سكن وفواتير",
  "تسوق",
  "صحة",
  "ترفيه",
  "تعليم",
  "أخرى",
];

/// تصنيفات الدخل.
const List<String> incomeCategories = [
  "مرتب",
  "شغل حر",
  "مكافأة",
  "أخرى",
];

List<String> categoriesFor(bool isIncome) =>
    isIncome ? incomeCategories : expenseCategories;

/// بيانات تجريبية واقعية حوالين الشهر الحالي واللي قبله،
/// عشان الرسوم والإحصائيات تبان مليانة من أول تشغيل.
List<TransactionEntry> seedEntries() {
  final now = DateTime.now();
  DateTime daysAgo(int days) =>
      DateTime(now.year, now.month, now.day).subtract(Duration(days: days));

  var counter = 0;
  TransactionEntry entry(
      String title, double amount, bool isIncome, String category, int days,
      [String note = ""]) {
    counter++;
    return TransactionEntry(
      id: "seed-$counter",
      title: title,
      amount: amount,
      isIncome: isIncome,
      category: category,
      date: daysAgo(days),
      note: note,
    );
  }

  return [
    entry("مرتب الشهر", 18000, true, "مرتب", 2),
    entry("شغل تصميم لعميل", 3500, true, "شغل حر", 9),
    entry("إيجار الشقة", 5500, false, "سكن وفواتير", 2),
    entry("فاتورة كهرباء", 640, false, "سكن وفواتير", 5),
    entry("إنترنت منزلي", 450, false, "سكن وفواتير", 6),
    entry("طلبات سوبر ماركت", 1850, false, "أكل وشرب", 1),
    entry("خضار وفاكهة من السوق", 420, false, "أكل وشرب", 3),
    entry("غدا مع الأصحاب", 380, false, "أكل وشرب", 4),
    entry("قهوة", 95, false, "أكل وشرب", 0),
    entry("بنزين العربية", 900, false, "مواصلات", 3),
    entry("مترو وكارت مواصلات", 200, false, "مواصلات", 7),
    entry("هدوم شتوي", 1400, false, "تسوق", 8),
    entry("صيدلية", 260, false, "صحة", 6),
    entry("سينما", 300, false, "ترفيه", 10),
    entry("اشتراك منصة تعليمية", 550, false, "تعليم", 11),
    // الشهر اللي فات
    entry("مرتب الشهر اللي فات", 18000, true, "مرتب", 32),
    entry("مكافأة مشروع", 2000, true, "مكافأة", 40),
    entry("إيجار الشقة", 5500, false, "سكن وفواتير", 32),
    entry("طلبات سوبر ماركت", 2100, false, "أكل وشرب", 35),
    entry("أكل بره", 750, false, "أكل وشرب", 38),
    entry("بنزين العربية", 1100, false, "مواصلات", 36),
    entry("صيانة عربية", 1600, false, "مواصلات", 44),
    entry("فاتورة كهرباء", 720, false, "سكن وفواتير", 42),
    entry("كشف دكتور أسنان", 800, false, "صحة", 47),
    entry("هدية عيد ميلاد", 600, false, "تسوق", 50),
    // من شهرين
    entry("مرتب", 17500, true, "مرتب", 62),
    entry("إيجار الشقة", 5500, false, "سكن وفواتير", 62),
    entry("طلبات سوبر ماركت", 1950, false, "أكل وشرب", 65),
    entry("مواصلات", 850, false, "مواصلات", 68),
    entry("ترفيه وخروجات", 900, false, "ترفيه", 70),
    entry("كورس أونلاين", 1200, false, "تعليم", 75),
  ];
}

List<SavingsGoal> seedGoals() {
  final now = DateTime.now();
  return [
    SavingsGoal(
      id: "goal-1",
      title: "صندوق الطوارئ",
      targetAmount: 30000,
      savedAmount: 12500,
      deadline: DateTime(now.year, now.month + 6, 1),
    ),
    SavingsGoal(
      id: "goal-2",
      title: "لابتوب جديد للشغل",
      targetAmount: 45000,
      savedAmount: 27000,
      deadline: DateTime(now.year, now.month + 4, 1),
    ),
    SavingsGoal(
      id: "goal-3",
      title: "رحلة الصيف",
      targetAmount: 15000,
      savedAmount: 15000,
      deadline: DateTime(now.year, now.month + 2, 1),
    ),
  ];
}

const double seedMonthlyBudget = 14000;
