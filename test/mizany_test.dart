import "package:flutter_test/flutter_test.dart";
import "package:mizany_budget/models/savings_goal.dart";
import "package:mizany_budget/models/transaction_entry.dart";
import "package:mizany_budget/utils/format.dart";

void main() {
  group("حسابات المعاملات", () {
    final entries = [
      TransactionEntry(
        id: "1",
        title: "مرتب",
        amount: 10000,
        isIncome: true,
        category: "مرتب",
        date: DateTime(2026, 12, 1),
      ),
      TransactionEntry(
        id: "2",
        title: "سوبر ماركت",
        amount: 1500,
        isIncome: false,
        category: "أكل وشرب",
        date: DateTime(2026, 12, 2),
      ),
      TransactionEntry(
        id: "3",
        title: "قهوة",
        amount: 100,
        isIncome: false,
        category: "أكل وشرب",
        date: DateTime(2026, 12, 3),
      ),
      TransactionEntry(
        id: "4",
        title: "بنزين",
        amount: 800,
        isIncome: false,
        category: "مواصلات",
        date: DateTime(2026, 12, 4),
      ),
    ];

    test("إجمالي الدخل والمصروف", () {
      expect(totalIncomeOf(entries), 10000);
      expect(totalExpenseOf(entries), 2400);
    });

    test("تجميع المصروفات بالتصنيف مرتب من الأكبر", () {
      final breakdown = expensesByCategory(entries);
      expect(breakdown["أكل وشرب"], 1600);
      expect(breakdown["مواصلات"], 800);
      expect(breakdown.keys.first, "أكل وشرب");
      expect(breakdown.containsKey("مرتب"), isFalse);
    });

    test("JSON رايح جاي", () {
      final restored = TransactionEntry.fromJson(entries.first.toJson());
      expect(restored.title, "مرتب");
      expect(restored.amount, 10000);
      expect(restored.isIncome, isTrue);
      expect(restored.date, DateTime(2026, 12, 1));
    });
  });

  group("أهداف الادخار", () {
    test("التقدم والمتبقي والإيداع", () {
      const goal = SavingsGoal(
        id: "g1",
        title: "لابتوب",
        targetAmount: 40000,
        savedAmount: 10000,
      );
      expect(goal.progress, 0.25);
      expect(goal.remaining, 30000);
      expect(goal.isCompleted, isFalse);

      final afterDeposit = goal.deposit(30000);
      expect(afterDeposit.savedAmount, 40000);
      expect(afterDeposit.isCompleted, isTrue);
      expect(afterDeposit.progress, 1.0);
    });

    test("JSON رايح جاي مع ميعاد", () {
      final goal = SavingsGoal(
        id: "g2",
        title: "رحلة",
        targetAmount: 15000,
        savedAmount: 5000,
        deadline: DateTime(2027, 6, 1),
      );
      final restored = SavingsGoal.fromJson(goal.toJson());
      expect(restored.title, "رحلة");
      expect(restored.deadline, DateTime(2027, 6, 1));
    });
  });

  group("التنسيق", () {
    test("تنسيق الفلوس بفواصل آلاف", () {
      expect(formatMoney(1234567), "1,234,567");
      expect(formatMoney(500), "500");
      expect(formatMoney(-2500), "-2,500");
    });

    test("تنسيق التاريخ بالعربي", () {
      expect(formatDate(DateTime(2026, 12, 5)), "5 ديسمبر 2026");
      expect(formatMonth(DateTime(2026, 1, 1)), "يناير 2026");
    });
  });
}
