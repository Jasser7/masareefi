import "package:flutter/material.dart";

import "../state/app_state.dart";
import "../theme/app_theme.dart";
import "../utils/format.dart";
import "../widgets/charts.dart";
import "../widgets/common_widgets.dart";
import "entry_form_screen.dart";

/// الشاشة الرئيسية: ملخص الشهر، الميزانية، والرسوم.
class DashboardScreen extends StatelessWidget {
  final AppState state;

  const DashboardScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final income = state.incomeInMonth(now);
    final expense = state.expenseInMonth(now);
    final balance = income - expense;
    final usage = state.budgetUsage(now);
    final breakdown = state.categoryBreakdown(now);
    final recent = state.entries.take(5).toList();
    final months = state.lastMonths(4);

    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "رصيد ${formatMonth(now)}",
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatMoneyWithCurrency(balance),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _summaryItem(
                        context,
                        Icons.arrow_downward,
                        "الدخل",
                        formatMoneyWithCurrency(income),
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        context,
                        Icons.arrow_upward,
                        "المصروفات",
                        formatMoneyWithCurrency(expense),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SectionTitle(title: "الميزانية الشهرية"),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "صرفت ${formatMoneyPair(expense, state.monthlyBudget)} ج.م من الميزانية",
                      ),
                    ),
                    Text(
                      formatPercent(usage),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: usage > 1
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: usage.clamp(0.0, 1.0),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(6),
                  color: usage > 1
                      ? theme.colorScheme.error
                      : usage > 0.8
                          ? Colors.orange
                          : theme.colorScheme.primary,
                ),
                const SizedBox(height: 10),
                Text(
                  usage > 1
                      ? "عديت الميزانية بـ ${formatMoneyWithCurrency(expense - state.monthlyBudget)}"
                      : "فاضل ${formatMoneyWithCurrency(state.monthlyBudget - expense)} لآخر الشهر",
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SectionTitle(title: "مصروفاتك رايحة فين؟"),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: breakdown.isEmpty
                ? const EmptyState(
                    icon: Icons.pie_chart_outline,
                    message:
                        "لسه مفيش مصروفات الشهر ده.\nضيف أول مصروف وهيظهر هنا توزيعه.",
                  )
                : Column(
                    children: [
                      DonutChart(
                        slices: [
                          for (final entry in breakdown.entries)
                            DonutSlice(
                              label: entry.key,
                              value: entry.value,
                              color: colorForCategory(entry.key),
                            ),
                        ],
                        centerTitle: "إجمالي المصروفات",
                        centerValue: formatMoneyWithCurrency(expense),
                      ),
                      const SizedBox(height: 16),
                      for (final entry in breakdown.entries)
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                              vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: colorForCategory(entry.key),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(entry.key)),
                              Text(
                                expense <= 0
                                    ? "0%"
                                    : formatPercent(entry.value / expense),
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                formatMoneyWithCurrency(entry.value),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      for (final entry in breakdown.entries)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                iconForCategory(entry.key),
                                size: 18,
                                color: colorForCategory(entry.key),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(width: 90, child: Text(entry.key)),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: expense <= 0
                                      ? 0
                                      : (entry.value / expense).clamp(0.0, 1.0),
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(6),
                                  color: colorForCategory(entry.key),
                                  backgroundColor: colorForCategory(entry.key)
                                      .withValues(alpha: 0.15),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        const SectionTitle(title: "الدخل والمصروف آخر شهور"),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: MonthlyBarsChart(
              bars: [
                for (final m in months)
                  MonthBar(
                    label: arabicMonths[m.month.month - 1],
                    income: m.income,
                    expense: m.expense,
                  ),
              ],
              incomeColor: theme.colorScheme.primary,
              expenseColor: Colors.deepOrange,
            ),
          ),
        ),
        const SectionTitle(title: "أحدث المعاملات"),
        if (recent.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            message: "مفيش معاملات لسه.",
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < recent.length; i++) ...[
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorForCategory(recent[i].category)
                          .withValues(alpha: 0.15),
                      child: Icon(
                        iconForCategory(recent[i].category),
                        color: colorForCategory(recent[i].category),
                      ),
                    ),
                    title: Text(recent[i].title),
                    subtitle: Text(
                        "${recent[i].category} • ${formatDate(recent[i].date)}"),
                    trailing: Text(
                      "${recent[i].isIncome ? '+' : '-'}${formatMoney(recent[i].amount)}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: recent[i].isIncome
                            ? theme.colorScheme.primary
                            : theme.colorScheme.error,
                      ),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            EntryFormScreen(state: state, existing: recent[i]),
                      ),
                    ),
                  ),
                  if (i < recent.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _summaryItem(
      BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onPrimaryContainer),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}
