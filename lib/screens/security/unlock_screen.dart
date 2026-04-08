import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _pinController = TextEditingController();
  bool _working = false;
  bool _attemptedBiometric = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final security = ref.read(lockControllerProvider);
    if (security.biometricEnabled &&
        security.biometricAvailable &&
        !_attemptedBiometric) {
      _attemptedBiometric = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _unlockWithBiometric();
      });
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlockWithPin() async {
    setState(() => _working = true);
    await ref.read(lockControllerProvider.notifier).unlockWithPin(
          _pinController.text.trim(),
        );
    if (mounted) {
      setState(() => _working = false);
    }
  }

  Future<void> _unlockWithBiometric() async {
    setState(() => _working = true);
    await ref.read(lockControllerProvider.notifier).unlockWithBiometric();
    if (mounted) {
      setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final security = ref.watch(lockControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Unlock DocMan',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your document vault is stored locally on this device.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 6,
                        onSubmitted: (_) => _unlockWithPin(),
                        decoration: const InputDecoration(
                          labelText: 'PIN',
                          hintText: 'Enter your PIN',
                        ),
                      ),
                      if (security.errorMessage != null) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          security.errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _working ? null : _unlockWithPin,
                          child: Text(_working ? 'Unlocking...' : 'Unlock'),
                        ),
                      ),
                      if (security.biometricEnabled &&
                          security.biometricAvailable) ...<Widget>[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _working ? null : _unlockWithBiometric,
                            icon: const Icon(Icons.fingerprint_rounded),
                            label: const Text('Use biometric unlock'),
                          ),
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
}

