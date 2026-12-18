import "package:flutter/material.dart";

import "../state/app_state.dart";
import "../utils/format.dart";
import "../widgets/common_widgets.dart";

/// الإعدادات: الميزانية الشهرية والوضع الليلي.
class SettingsScreen extends StatefulWidget {
  final AppState state;

  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _budgetController;

  @override
  void initState() {
    super.initState();
    _budgetController = TextEditingController(
      text: widget.state.monthlyBudget.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        const SectionTitle(title: "الميزانية"),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "ميزانيتك الحالية: ${formatMoneyWithCurrency(state.monthlyBudget)} في الشهر",
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _budgetController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: "الميزانية الشهرية (جنيه)",
                    prefixIcon: Icon(Icons.account_balance_wallet),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    final parsed =
                        double.tryParse(_budgetController.text.trim());
                    if (parsed != null && parsed > 0) {
                      state.setMonthlyBudget(parsed);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("اتحفظت الميزانية")),
                      );
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text("حفظ الميزانية"),
                ),
              ],
            ),
          ),
        ),
        const SectionTitle(title: "المظهر"),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text("الوضع الليلي"),
            subtitle: const Text("بيتحفظ اختيارك على الجهاز"),
            value: state.darkMode,
            onChanged: state.setDarkMode,
          ),
        ),
        const SectionTitle(title: "عن التطبيق"),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text("مصاريفي"),
            subtitle: Text(
              "تطبيق عربي لإدارة المصروفات والميزانية وأهداف الادخار. "
              "كل بياناتك محفوظة على جهازك بس، من غير حساب ومن غير إنترنت.",
            ),
          ),
        ),
      ],
    );
  }
}
