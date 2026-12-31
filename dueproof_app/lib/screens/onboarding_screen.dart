import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/app_labels.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.state,
    required this.labels,
  });

  final DueProofState state;
  final AppLabels labels;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 36),
              const Text(
                'DueProof',
                style: TextStyle(
                  fontSize: 38,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF171717),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'हिंदी | मराठी | English',
                style: TextStyle(fontSize: 20),
              ),
              const Spacer(),
              _LanguageButton(
                text: 'हिंदी',
                onTap: () => _choose(context, 'hi'),
              ),
              const SizedBox(height: 14),
              _LanguageButton(
                text: 'मराठी',
                onTap: () => _choose(context, 'mr'),
              ),
              const SizedBox(height: 14),
              _LanguageButton(
                text: 'English',
                onTap: () => _choose(context, 'en'),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context, String language) async {
    await state.setLanguage(language);
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF171717),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF171717), width: 2),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
