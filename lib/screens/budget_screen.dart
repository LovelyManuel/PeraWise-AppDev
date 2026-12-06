import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _budgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ExpenseProvider>();
      if (provider.budget > 0) {
        _budgetController.text = provider.budget.toStringAsFixed(2);
      } else {
        _budgetController.text = '15000';
      }
    });
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await provider.setBudget(double.parse(_budgetController.text));
      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.text('budget.saveError'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final money = NumberFormat.currency(
      locale: provider.language.locale.toString(),
      symbol: '₱',
      decimalDigits: 2,
    );
    final currentBudget = provider.budget > 0 ? provider.budget : 15000.0;
    final spent = provider.monthlyTotal;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('budget.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Text(
                    strings.text('budget.plan'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: colors.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('budget.current'),
                            style: const TextStyle(color: Color(0xFFEAF3EC)),
                          ),
                          Text(
                            money.format(currentBudget),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${strings.text('home.spent')}: ${money.format(spent)}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _budgetController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: strings.text('budget.monthlyAmount'),
                      hintText: '15000',
                      prefixIcon: Icon(
                        Icons.account_balance_wallet_outlined,
                        color: colors.primary,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return strings.text('budget.enter');
                      }
                      final amount = double.tryParse(value);
                      if (amount == null) {
                        return strings.text('form.amountInvalid');
                      }
                      if (amount <= 0) {
                        return strings.text('budget.positive');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE86A17),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saveBudget,
                    child: Text(
                      strings.text('budget.save'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
