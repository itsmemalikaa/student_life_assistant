import 'package:flutter/material.dart';

import '../models/account.dart';
import '../theme/app_theme.dart';
import '../widgets/bouncy.dart';
import '../widgets/header_bar.dart';

/// Sambutan untuk pengguna yang pernah masuk (login dengan nama).
class WelcomeBackScreen extends StatefulWidget {
  const WelcomeBackScreen({
    super.key,
    required this.name,
    required this.onContinue,
    required this.onNotYou,
  });

  final String name;
  final Future<void> Function() onContinue;
  final VoidCallback onNotYou;

  @override
  State<WelcomeBackScreen> createState() => _WelcomeBackScreenState();
}

class _WelcomeBackScreenState extends State<WelcomeBackScreen> {
  bool _isLoading = false;

  Future<void> _continue() async {
    setState(() => _isLoading = true);
    await widget.onContinue();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      icon: Icons.waving_hand_outlined,
      title: 'Halo, ${widget.name}!',
      subtitle: 'Senang bertemu kembali.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isLoading ? null : _continue,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(_isLoading ? 'Memuat datamu...' : 'Masuk'),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Bukan kamu?'),
              TextButton(
                onPressed: _isLoading ? null : widget.onNotYou,
                child: const Text('Ganti nama'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Daftar pengguna yang pernah masuk di perangkat ini.
class AccountPickerScreen extends StatelessWidget {
  const AccountPickerScreen({
    super.key,
    required this.accounts,
    required this.onPick,
    required this.onAddNew,
    this.onBack,
  });

  final List<Account> accounts;
  final ValueChanged<Account> onPick;
  final VoidCallback onAddNew;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      icon: Icons.people_alt_outlined,
      title: 'Siapa yang mau masuk?',
      subtitle: 'Pilih namamu untuk membuka data milikmu.',
      onBack: onBack,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < accounts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Bouncy(
                child: Material(
                  color: const Color(0xFFF6F5FB),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onPick(accounts[i]),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.wine,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              accounts[i].name[0].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              accounts[i].name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.wine,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddNew,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Pengguna baru'),
            ),
          ),
        ],
      ),
    );
  }
}
