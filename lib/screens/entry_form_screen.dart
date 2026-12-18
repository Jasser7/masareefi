import "package:flutter/material.dart";

import "../data/seed_data.dart";
import "../models/transaction_entry.dart";
import "../state/app_state.dart";
import "../theme/app_theme.dart";
import "../utils/format.dart";
import "../widgets/common_widgets.dart";

/// شاشة إضافة / تعديل معاملة (دخل أو مصروف).
class EntryFormScreen extends StatefulWidget {
  final AppState state;
  final TransactionEntry? existing;

  const EntryFormScreen({super.key, required this.state, this.existing});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late bool _isIncome;
  late String _category;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? "");
    _amountController = TextEditingController(
      text: existing == null ? "" : existing.amount.toStringAsFixed(0),
    );
    _noteController = TextEditingController(text: existing?.note ?? "");
    _isIncome = existing?.isIncome ?? false;
    _category = existing?.category ?? expenseCategories.first;
    _date = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _setType(bool isIncome) {
    setState(() {
      _isIncome = isIncome;
      if (!categoriesFor(isIncome).contains(_category)) {
        _category = categoriesFor(isIncome).first;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountController.text.trim());
    final existing = widget.existing;
    if (existing == null) {
      widget.state.addEntry(TransactionEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        amount: amount,
        isIncome: _isIncome,
        category: _category,
        date: _date,
        note: _noteController.text.trim(),
      ));
    } else {
      widget.state.updateEntry(existing.copyWith(
        title: _titleController.text.trim(),
        amount: amount,
        isIncome: _isIncome,
        category: _category,
        date: _date,
        note: _noteController.text.trim(),
      ));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "تعديل المعاملة" : "معاملة جديدة"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text("مصروف"),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: true,
                  label: Text("دخل"),
                  icon: Icon(Icons.arrow_downward),
                ),
              ],
              selected: {_isIncome},
              onSelectionChanged: (selection) => _setType(selection.first),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "العنوان",
                hintText: "مثال: طلبات سوبر ماركت",
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? "اكتب عنوان المعاملة"
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: "المبلغ (جنيه)",
                prefixIcon: Icon(Icons.payments),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse((value ?? "").trim());
                if (parsed == null || parsed <= 0) {
                  return "اكتب مبلغ صحيح أكبر من صفر";
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text("التصنيف", style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in categoriesFor(_isIncome))
                  ChoiceChip(
                    avatar: Icon(iconForCategory(category), size: 18),
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: const Icon(Icons.calendar_month),
              title: const Text("التاريخ"),
              subtitle: Text(formatDate(_date)),
              trailing: const Icon(Icons.edit_calendar),
              onTap: () async {
                final picked = await pickDate(context, _date);
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: "ملاحظة (اختياري)",
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(isEditing ? "حفظ التعديلات" : "إضافة المعاملة"),
            ),
          ],
        ),
      ),
    );
  }
}
