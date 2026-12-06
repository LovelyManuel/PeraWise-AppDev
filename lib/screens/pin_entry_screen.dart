import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';

class PinEntryScreen extends StatefulWidget {
  const PinEntryScreen({super.key});

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;
  bool _working = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit(bool isSetup) async {
    if (!_formKey.currentState!.validate()) return;
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    setState(() {
      _error = null;
      _working = true;
    });

    final provider = context.read<ExpenseProvider>();
    try {
      if (isSetup) {
        if (_pinController.text != _confirmController.text) {
          setState(() => _error = strings.text('pin.mismatch'));
          return;
        }
        await provider.setPin(_pinController.text);
      } else if (!provider.unlockWithPin(_pinController.text)) {
        setState(() => _error = strings.text('pin.incorrect'));
      }
    } catch (error) {
      setState(() {
        _error = strings.text('pin.saveError', {'error': '$error'});
      });
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _resetPin() async {
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.text('pin.resetTitle')),
        content: Text(strings.text('pin.resetBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.text('common.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.text('pin.reset')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<ExpenseProvider>().resetPin();
      _pinController.clear();
      _confirmController.clear();
      setState(() => _error = null);
    } catch (error) {
      setState(() {
        _error = strings.text('pin.resetError', {'error': '$error'});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final strings = AppStrings(provider.language);
    final isSetup = !provider.hasPin;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'PeraWiselogo.jpg',
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                          semanticLabel: 'PeraWise logo',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.text(isSetup ? 'pin.secure' : 'pin.welcome'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isSetup
                            ? strings.text('pin.createIntro')
                            : strings.text('pin.unlockIntro'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      _pinField(
                        controller: _pinController,
                        label: strings.text(
                          isSetup ? 'pin.create' : 'pin.label',
                        ),
                      ),
                      if (isSetup) ...[
                        const SizedBox(height: 14),
                        _pinField(
                          controller: _confirmController,
                          label: strings.text('pin.confirm'),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFE86A17),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _working ? null : () => _submit(isSetup),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _working
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                strings.text(
                                  isSetup ? 'pin.create' : 'pin.unlock',
                                ),
                              ),
                      ),
                      if (!isSetup) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _working ? null : _resetPin,
                          child: Text(strings.text('pin.reset')),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pinField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 6,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: (value) {
        if (value == null || !RegExp(r'^\d{4,6}$').hasMatch(value)) {
          return AppStrings(context.read<ExpenseProvider>().language)
              .text('pin.length');
        }
        return null;
      },
    );
  }
}
