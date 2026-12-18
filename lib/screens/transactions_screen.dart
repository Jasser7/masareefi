import "package:flutter/material.dart";

import "../data/seed_data.dart";
import "../models/transaction_entry.dart";
import "../state/app_state.dart";
import "../theme/app_theme.dart";
import "../utils/format.dart";
import "../widgets/common_widgets.dart";
import "entry_form_screen.dart";

/// قائمة المعاملات مع بحث وفلترة بالتصنيف والشهر والنوع.
class TransactionsScreen extends StatefulWidget {
  final AppState state;

  const TransactionsScreen({super.key, required this.state});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _query = "";
  String? _category;
  bool? _isIncome; // null = الكل
  DateTime? _month; // null = كل الشهور

  List<TransactionEntry> get _filtered {
    return widget.state.entries.where((entry) {
      if (_isIncome != null && entry.isIncome != _isIncome) return false;
      if (_category != null && entry.category != _category) return false;
      if (_month != null && !isSameMonth(entry.date, _month!)) return false;
      if (_query.isNotEmpty &&
          !entry.title.contains(_query) &&
          !entry.note.contains(_query) &&
          !entry.category.contains(_query)) {
        return false;
      }
      return true;
    }).toList();
  }

  List<DateTime> get _availableMonths {
    final seen = <String>{};
    final months = <DateTime>[];
    for (final entry in widget.state.entries) {
      final key = "${entry.date.year}-${entry.date.month}";
      if (seen.add(key)) {
        months.add(DateTime(entry.date.year, entry.date.month, 1));
      }
    }
    months.sort((a, b) => b.compareTo(a));
    return months;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;
    final income = totalIncomeOf(filtered);
    final expense = totalExpenseOf(filtered);
    final allCategories =
        [...expenseCategories, ...incomeCategories].toSet().toList();

    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: "دوّر بالعنوان أو التصنيف أو ملاحظة...",
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) => setState(() => _query = value.trim()),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text("الكل"),
              selected: _isIncome == null,
              onSelected: (_) => setState(() => _isIncome = null),
            ),
            ChoiceChip(
              label: const Text("دخل"),
              selected: _isIncome == true,
              onSelected: (_) => setState(() => _isIncome = true),
            ),
            ChoiceChip(
              label: const Text("مصروفات"),
              selected: _isIncome == false,
              onSelected: (_) => setState(() => _isIncome = false),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text("كل التصنيفات"),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              for (final category in allCategories) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text("كل الشهور"),
                selected: _month == null,
                onSelected: (_) => setState(() => _month = null),
              ),
              for (final month in _availableMonths) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(formatMonth(month)),
                  selected: _month != null && isSameMonth(_month!, month),
                  onSelected: (_) => setState(() => _month = month),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${filtered.length} معاملة"),
                Text(
                  ltrNum("+${formatMoney(income)} / -${formatMoney(expense)}"),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            message: "مفيش معاملات مطابقة للبحث أو الفلترة دي.",
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < filtered.length; i++) ...[
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorForCategory(filtered[i].category)
                          .withValues(alpha: 0.15),
                      child: Icon(
                        iconForCategory(filtered[i].category),
                        color: colorForCategory(filtered[i].category),
                      ),
                    ),
                    title: Text(filtered[i].title),
                    subtitle: Text(
                      "${filtered[i].category} • ${formatDate(filtered[i].date)}"
                      "${filtered[i].note.isEmpty ? '' : ' • ${filtered[i].note}'}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${filtered[i].isIncome ? '+' : '-'}${formatMoney(filtered[i].amount)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: filtered[i].isIncome
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: "حذف",
                          onPressed: () async {
                            final confirmed = await confirmDelete(
                              context,
                              "متأكد إنك عايز تحذف «${filtered[i].title}»؟",
                            );
                            if (confirmed) {
                              widget.state.deleteEntry(filtered[i].id);
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EntryFormScreen(
                            state: widget.state, existing: filtered[i]),
                      ),
                    ),
                  ),
                  if (i < filtered.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
