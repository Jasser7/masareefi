/// هدف ادخار: مبلغ مستهدف واللي اتحوش منه لحد دلوقتي.
class SavingsGoal {
  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime? deadline;

  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    this.deadline,
  });

  /// نسبة التقدم من 0 لـ 1.
  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  double get remaining =>
      (targetAmount - savedAmount).clamp(0.0, double.infinity);

  bool get isCompleted => savedAmount >= targetAmount && targetAmount > 0;

  SavingsGoal copyWith({
    String? title,
    double? targetAmount,
    double? savedAmount,
    DateTime? deadline,
  }) {
    return SavingsGoal(
      id: id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      deadline: deadline ?? this.deadline,
    );
  }

  /// إضافة إيداع جديد للهدف.
  SavingsGoal deposit(double amount) =>
      copyWith(savedAmount: savedAmount + amount);

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "targetAmount": targetAmount,
        "savedAmount": savedAmount,
        "deadline": deadline?.toIso8601String(),
      };

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    final deadlineRaw = json["deadline"] as String?;
    return SavingsGoal(
      id: json["id"] as String,
      title: json["title"] as String,
      targetAmount: (json["targetAmount"] as num).toDouble(),
      savedAmount: (json["savedAmount"] as num?)?.toDouble() ?? 0,
      deadline: deadlineRaw == null ? null : DateTime.parse(deadlineRaw),
    );
  }
}
