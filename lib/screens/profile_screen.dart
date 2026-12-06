import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/app_strings.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static Future<void> confirmLogout(BuildContext context) async {
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.text('profile.logoutTitle')),
        content: Text(strings.text('profile.logoutBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.text('common.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.text('profile.logout')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<ExpenseProvider>().logout();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _setDarkMode(BuildContext context, bool value) async {
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    try {
      await context.read<ExpenseProvider>().setDarkMode(value);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.text('profile.darkError', {'error': '$error'}),
          ),
        ),
      );
    }
  }

  Future<void> _setLanguage(BuildContext context, AppLanguage language) async {
    final strings = AppStrings(context.read<ExpenseProvider>().language);
    try {
      await context.read<ExpenseProvider>().setLanguage(language);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.text('profile.languageError', {'error': '$error'}),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final colors = Theme.of(context).colorScheme;
    final strings = AppStrings(provider.language);

    return Scaffold(
      appBar: AppBar(title: Text(strings.text('profile.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: colors.surfaceContainerHighest,
                        child: Icon(
                          Icons.person_outline,
                          size: 32,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.text('profile.name'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(strings.text('profile.description')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.text('profile.language'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppLanguage.values.map((language) {
                          final selected = provider.language == language;
                          return ChoiceChip(
                            label: Text(language.label),
                            selected: selected,
                            selectedColor: colors.primary,
                            backgroundColor: colors.surfaceContainerHighest,
                            labelStyle: TextStyle(
                              color: selected
                                  ? colors.onPrimary
                                  : colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            side: BorderSide.none,
                            onSelected: (_) => _setLanguage(context, language),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        provider.hasPin ? Icons.lock : Icons.lock_open,
                        color: colors.primary,
                      ),
                      title: Text(strings.text('profile.pinStatus')),
                      subtitle: Text(
                        strings.text(
                          provider.hasPin
                              ? 'profile.pinEnabled'
                              : 'profile.pinMissing',
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Icon(
                        provider.isDarkMode
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: colors.primary,
                      ),
                      title: Text(strings.text('profile.darkMode')),
                      subtitle: Text(strings.text('profile.darkDescription')),
                      value: provider.isDarkMode,
                      onChanged: (value) => _setDarkMode(context, value),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.password_outlined,
                        color: colors.primary,
                      ),
                      title: Text(
                        strings.text(
                          provider.hasPin
                              ? 'profile.changePin'
                              : 'profile.setPin',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChangePinScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => ProfileScreen.confirmLogout(context),
                icon: const Icon(Icons.logout),
                label: Text(strings.text('profile.logout')),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE86A17),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_newController.text != _confirmController.text) {
      setState(() {
        _error = AppStrings(context.read<ExpenseProvider>().language)
            .text('pin.newMismatch');
      });
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await context.read<ExpenseProvider>().changePin(
        _currentController.text,
        _newController.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        final strings = AppStrings(context.read<ExpenseProvider>().language);
        setState(() {
          _error = error is ArgumentError
              ? strings.text('pin.currentIncorrect')
              : strings.text('pin.saveError', {'error': '$error'});
        });
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final hasPin = provider.hasPin;
    final strings = AppStrings(provider.language);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.text(hasPin ? 'profile.changePin' : 'profile.setPin'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (hasPin) ...[
                    _pinInput(_currentController, strings.text('pin.current')),
                    const SizedBox(height: 14),
                  ],
                  _pinInput(_newController, strings.text('pin.new')),
                  const SizedBox(height: 14),
                  _pinInput(_confirmController, strings.text('pin.confirmNew')),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xFFE86A17),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1E5631),
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(
                      strings.text(_isSaving ? 'pin.saving' : 'pin.save'),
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

  Widget _pinInput(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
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
