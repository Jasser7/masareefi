/// معاملة مالية واحدة: دخل أو مصروف.
class TransactionEntry {
  final String id;
  final String title;
  final double amount;
  final bool isIncome;
  final String category;
  final DateTime date;
  final String note;

  const TransactionEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.category,
    required this.date,
    this.note = "",
  });

  TransactionEntry copyWith({
    String? title,
    double? amount,
    bool? isIncome,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return TransactionEntry(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      isIncome: isIncome ?? this.isIncome,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "amount": amount,
        "isIncome": isIncome,
        "category": category,
        "date": date.toIso8601String(),
        "note": note,
      };

  factory TransactionEntry.fromJson(Map<String, dynamic> json) {
    return TransactionEntry(
      id: json["id"] as String,
      title: json["title"] as String,
      amount: (json["amount"] as num).toDouble(),
      isIncome: json["isIncome"] as bool,
      category: json["category"] as String,
      date: DateTime.parse(json["date"] as String),
      note: (json["note"] as String?) ?? "",
    );
  }
}

/// إجمالي الدخل من قائمة معاملات.
double totalIncomeOf(List<TransactionEntry> entries) =>
    entries.where((e) => e.isIncome).fold(0.0, (sum, e) => sum + e.amount);

/// إجمالي المصروفات من قائمة معاملات.
double totalExpenseOf(List<TransactionEntry> entries) =>
    entries.where((e) => !e.isIncome).fold(0.0, (sum, e) => sum + e.amount);

/// تجميع المصروفات حسب التصنيف، مرتبة من الأكبر للأصغر.
Map<String, double> expensesByCategory(List<TransactionEntry> entries) {
  final result = <String, double>{};
  for (final entry in entries) {
    if (!entry.isIncome) {
      result[entry.category] = (result[entry.category] ?? 0) + entry.amount;
    }
  }
  final sorted = result.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return Map.fromEntries(sorted);
}
