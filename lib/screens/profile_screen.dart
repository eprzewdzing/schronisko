import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inzynierka/constants/person_options.dart';
import 'package:inzynierka/models/person.dart';
import 'package:inzynierka/providers/auth_provider.dart';
import 'package:inzynierka/providers/person_provider.dart';
import 'package:inzynierka/utils/text_formatters.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personAsync = ref.watch(currentPersonProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mój profil')),
      body: personAsync.when(
        data: (person) {
          if (person == null) {
            return const Center(child: Text('Nie znaleziono profilu.'));
          }
          return _ProfileForm(person: person);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Błąd podczas ładowania profilu: $e')),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  final Person person;

  const _ProfileForm({required this.person});

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.person.firstName);
    _lastNameController = TextEditingController(text: widget.person.lastName);
    _phoneController = TextEditingController(text: widget.person.phone ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _cleanPhone(String value) => value.replaceAll(RegExp(r'[\s-]'), '');

  String? _validatePhone(String? value) {
    final cleaned = _cleanPhone(value ?? '');
    if (cleaned.isEmpty) return null;
    if (!RegExp(r'^(\+48)?[0-9]{9}$').hasMatch(cleaned)) {
      return 'Podaj poprawny numer telefonu (9 cyfr)';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final phone = _cleanPhone(_phoneController.text);

      await ref.read(personServiceProvider).updateProfile(
        widget.person.id,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phone: phone.isEmpty ? null : phone,
      );

      ref.invalidate(currentPersonProvider);
      ref.invalidate(personListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zapisano zmiany')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd podczas zapisu: $e')),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _firstNameController,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [TitleCaseTextFormatter()],
              decoration: const InputDecoration(labelText: 'Imię'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Podaj imię';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lastNameController,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [TitleCaseTextFormatter()],
              decoration: const InputDecoration(labelText: 'Nazwisko'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Podaj nazwisko';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefon',
                helperText: 'Opcjonalnie, np. 600 100 200',
              ),
              validator: _validatePhone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: widget.person.email,
              readOnly: true,
              enabled: false,
              decoration: const InputDecoration(labelText: 'E-mail'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: roleLabels[widget.person.role] ?? widget.person.role,
              readOnly: true,
              enabled: false,
              decoration: const InputDecoration(labelText: 'Rola'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _save,
                child: _isSubmitting
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Zapisz'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}