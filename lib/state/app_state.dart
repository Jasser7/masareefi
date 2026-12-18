import "dart:convert";

import "package:flutter/material.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../data/seed_data.dart";
import "../models/savings_goal.dart";
import "../models/transaction_entry.dart";
import "../utils/format.dart";

/// حالة التطبيق: المعاملات، أهداف الادخار، الميزانية، الوضع الليلي.
/// كل حاجة بتتحفظ محليًا بـ shared_preferences على شكل JSON.
class AppState extends ChangeNotifier {
  static const _entriesKey = "mizany_entries_v1";
  static const _goalsKey = "mizany_goals_v1";
  static const _budgetKey = "mizany_budget_v1";
  static const _darkKey = "mizany_dark_v1";

  List<TransactionEntry> _entries = [];
  List<SavingsGoal> _goals = [];
  double _monthlyBudget = seedMonthlyBudget;
  bool _darkMode = false;
  bool _loaded = false;

  List<TransactionEntry> get entries {
    final sorted = [..._entries]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  List<SavingsGoal> get goals => List.unmodifiable(_goals);
  double get monthlyBudget => _monthlyBudget;
  bool get darkMode => _darkMode;
  bool get loaded => _loaded;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final entriesRaw = prefs.getString(_entriesKey);
    if (entriesRaw == null) {
      _entries = seedEntries();
      _goals = seedGoals();
      _monthlyBudget = seedMonthlyBudget;
      await _saveAll(prefs);
    } else {
      _entries = (jsonDecode(entriesRaw) as List<dynamic>)
          .map((e) => TransactionEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      final goalsRaw = prefs.getString(_goalsKey);
      _goals = goalsRaw == null
          ? []
          : (jsonDecode(goalsRaw) as List<dynamic>)
              .map((e) => SavingsGoal.fromJson(e as Map<String, dynamic>))
              .toList();
      _monthlyBudget = prefs.getDouble(_budgetKey) ?? seedMonthlyBudget;
    }
    _darkMode = prefs.getBool(_darkKey) ?? false;
    _loaded = true;
    notifyListeners();
  }

  Future<void> _saveAll(SharedPreferences prefs) async {
    await prefs.setString(
        _entriesKey, jsonEncode(_entries.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _goalsKey, jsonEncode(_goals.map((g) => g.toJson()).toList()));
    await prefs.setDouble(_budgetKey, _monthlyBudget);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await _saveAll(prefs);
  }

  // ---- معاملات ----

  void addEntry(TransactionEntry entry) {
    _entries = [..._entries, entry];
    notifyListeners();
    _persist();
  }

  void updateEntry(TransactionEntry entry) {
    _entries = [
      for (final e in _entries)
        if (e.id == entry.id) entry else e,
    ];
    notifyListeners();
    _persist();
  }

  void deleteEntry(String id) {
    _entries = _entries.where((e) => e.id != id).toList();
    notifyListeners();
    _persist();
  }

  // ---- أهداف الادخار ----

  void addGoal(SavingsGoal goal) {
    _goals = [..._goals, goal];
    notifyListeners();
    _persist();
  }

  void depositToGoal(String goalId, double amount) {
    _goals = [
      for (final g in _goals)
        if (g.id == goalId) g.deposit(amount) else g,
    ];
    notifyListeners();
    _persist();
  }

  void deleteGoal(String id) {
    _goals = _goals.where((g) => g.id != id).toList();
    notifyListeners();
    _persist();
  }

  // ---- إعدادات ----

  void setMonthlyBudget(double value) {
    _monthlyBudget = value;
    notifyListeners();
    _persist();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, value);
  }

  // ---- حسابات ----

  List<TransactionEntry> entriesInMonth(DateTime month) =>
      _entries.where((e) => isSameMonth(e.date, month)).toList();

  double incomeInMonth(DateTime month) => totalIncomeOf(entriesInMonth(month));

  double expenseInMonth(DateTime month) =>
      totalExpenseOf(entriesInMonth(month));

  double balanceInMonth(DateTime month) =>
      incomeInMonth(month) - expenseInMonth(month);

  /// نسبة صرف الميزانية الشهرية (مصروفات الشهر / الميزانية).
  double budgetUsage(DateTime month) =>
      _monthlyBudget <= 0 ? 0 : expenseInMonth(month) / _monthlyBudget;

  Map<String, double> categoryBreakdown(DateTime month) =>
      expensesByCategory(entriesInMonth(month));

  /// مصروفات آخر [count] شهور (الأقدم الأول) لرسم الأعمدة.
  List<({DateTime month, double income, double expense})> lastMonths(
      int count) {
    final now = DateTime.now();
    return List.generate(count, (i) {
      final month = DateTime(now.year, now.month - (count - 1 - i), 1);
      return (
        month: month,
        income: incomeInMonth(month),
        expense: expenseInMonth(month),
      );
    });
  }

  double get totalSaved => _goals.fold(0.0, (sum, g) => sum + g.savedAmount);
}
