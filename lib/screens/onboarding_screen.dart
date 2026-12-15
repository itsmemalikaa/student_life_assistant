import 'package:flutter/material.dart';

import '../widgets/header_bar.dart';

/// Halaman perkenalan (pendaftaran pengguna baru).
/// Kalau nama yang diketik sudah pernah terdaftar di perangkat ini,
/// pengguna langsung masuk ke datanya yang lama.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onSubmit, this.onBack});

  final Future<void> Function(String name) onSubmit;
  final VoidCallback? onBack; // muncul jika sudah ada pengguna lain

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await widget.onSubmit(_nameController.text.trim());
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      icon: Icons.school_outlined,
      title: 'Hai, kenalan dulu yuk!',
      subtitle: 'Siapa nama kamu? Kalau namamu sudah pernah dipakai '
          'di perangkat ini, datamu akan langsung muncul lagi.',
      onBack: widget.onBack,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _start(),
              decoration: const InputDecoration(
                labelText: 'Nama panggilan',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Isi nama dulu ya'
                  : null,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _start,
                child: Text(_isSaving ? 'Menyiapkan...' : 'Mulai'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
