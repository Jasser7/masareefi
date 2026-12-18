import "package:flutter/material.dart";

import "../models/savings_goal.dart";
import "../state/app_state.dart";
import "../utils/format.dart";
import "../widgets/common_widgets.dart";

/// أهداف الادخار: تقدم كل هدف وإضافة إيداعات.
class GoalsScreen extends StatelessWidget {
  final AppState state;

  const GoalsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goals = state.goals;
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(20),
            child: Row(
              children: [
                Icon(Icons.savings,
                    size: 40, color: theme.colorScheme.onSecondaryContainer),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("إجمالي اللي حوشته"),
                    Text(
                      formatMoneyWithCurrency(state.totalSaved),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SectionTitle(title: "أهدافك"),
        if (goals.isEmpty)
          const EmptyState(
            icon: Icons.flag_outlined,
            message: "لسه مفيش أهداف ادخار.\nضيف أول هدف وابدأ حوش له.",
          )
        else
          for (final goal in goals) ...[
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          goal.isCompleted
                              ? Icons.emoji_events
                              : Icons.flag_outlined,
                          color: goal.isCompleted
                              ? Colors.amber.shade700
                              : theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            goal.title,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          formatPercent(goal.progress),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: "حذف الهدف",
                          onPressed: () async {
                            final confirmed = await confirmDelete(
                              context,
                              "متأكد إنك عايز تحذف هدف «${goal.title}»؟",
                            );
                            if (confirmed) state.deleteGoal(goal.id);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: goal.progress,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "حوشت ${formatMoneyPair(goal.savedAmount, goal.targetAmount)} ج.م"
                      "${goal.isCompleted ? ' — وصلت لهدفك، مبروك!' : ' • فاضل ${formatMoneyWithCurrency(goal.remaining)}'}",
                      style: theme.textTheme.bodySmall,
                    ),
                    if (goal.deadline != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        "الميعاد المستهدف: ${formatDate(goal.deadline!)}",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => _showDepositDialog(context, goal),
                      icon: const Icon(Icons.add),
                      label: const Text("ضيف إيداع"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _showAddGoalDialog(context),
          icon: const Icon(Icons.add),
          label: const Text("هدف ادخار جديد"),
        ),
        const SizedBox(height: 96),
      ],
    );
  }

  Future<void> _showDepositDialog(
      BuildContext context, SavingsGoal goal) async {
    final controller = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("إيداع في «${goal.title}»"),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: "مبلغ الإيداع (جنيه)",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("إلغاء"),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(controller.text.trim());
              if (parsed != null && parsed > 0) {
                Navigator.of(dialogContext).pop(parsed);
              }
            },
            child: const Text("إيداع"),
          ),
        ],
      ),
    );
    if (amount != null) state.depositToGoal(goal.id, amount);
  }

  Future<void> _showAddGoalDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final targetController = TextEditingController();
    DateTime? deadline;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("هدف ادخار جديد"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: "اسم الهدف",
                  hintText: "مثال: عربية جديدة",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: "المبلغ المستهدف (جنيه)",
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                leading: const Icon(Icons.calendar_month),
                title: Text(deadline == null
                    ? "اختار ميعاد مستهدف (اختياري)"
                    : formatDate(deadline!)),
                onTap: () async {
                  final picked =
                      await pickDate(dialogContext, deadline ?? DateTime.now());
                  if (picked != null) {
                    setDialogState(() => deadline = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text("إلغاء"),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text("إضافة"),
            ),
          ],
        ),
      ),
    );
    final target = double.tryParse(targetController.text.trim());
    if (saved == true &&
        titleController.text.trim().isNotEmpty &&
        target != null &&
        target > 0) {
      state.addGoal(SavingsGoal(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: titleController.text.trim(),
        targetAmount: target,
        deadline: deadline,
      ));
    }
  }
}
