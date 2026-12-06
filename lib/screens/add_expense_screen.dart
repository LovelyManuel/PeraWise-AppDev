import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense; // null = adding, not null = editing

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _categories = ['Food', 'Transport', 'School', 'Load', 'Other'];

  String? _category;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    if (e != null) {
      _amountController.text = e.amount.toString();
      _noteController.text = e.note;
      _category = e.category;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final provider = context.read<ExpenseProvider>();
    final picked = await showDatePicker(
      context: context,
      locale: provider.language.locale,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      setState(() {});
      return;
    }

    final expense = Expense(
      id: widget.expense?.id,
      amount: double.parse(_amountController.text),
      category: _category!,
      date: _date,
      note: _noteController.text.trim(),
    );

    final provider = context.read<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      if (widget.expense == null) {
        await provider.addExpense(expense);
      } else {
        await provider.updateExpense(expense);
      }
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.text('form.saveError'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    final colors = Theme.of(context).colorScheme;
    final strings = AppStrings(context.watch<ExpenseProvider>().language);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.text(isEditing ? 'form.editTitle' : 'form.addTitle'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('form.details'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: strings.text('form.amount'),
                              hintText: '0.00',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return strings.text('form.amountRequired');
                              }
                              final amount = double.tryParse(value);
                              if (amount == null) {
                                return strings.text('form.amountInvalid');
                              }
                              if (amount <= 0) {
                                return strings.text('form.amountPositive');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _noteController,
                            maxLength: 100,
                            decoration: InputDecoration(
                              labelText: strings.text('form.note'),
                              hintText: strings.text('form.noteHint'),
                              prefixIcon: Icon(Icons.edit_outlined),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            strings.text('form.category'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _categories.map((category) {
                              final selected = _category == category;
                              return ChoiceChip(
                                label: Text(strings.category(category)),
                                selected: selected,
                                selectedColor: colors.primary,
                                backgroundColor: colors.surfaceContainerHighest,
                                labelStyle: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : colors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                onSelected: (_) {
                                  setState(() => _category = category);
                                },
                              );
                            }).toList(),
                          ),
                          if (_category == null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                strings.text('form.categoryRequired'),
                                style: TextStyle(
                                  color: colors.secondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          Text(
                            strings.text('form.date'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colors.outlineVariant,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    DateFormat.yMMMd(
                                      context
                                          .read<ExpenseProvider>()
                                          .language
                                          .locale
                                          .toString(),
                                    ).format(_date),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.keyboard_arrow_down),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
                    onPressed: _save,
                    child: Text(
                      strings.text(
                        isEditing ? 'form.update' : 'form.save',
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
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
