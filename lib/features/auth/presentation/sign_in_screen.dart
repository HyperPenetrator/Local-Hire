import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/core/theme/app_tokens.dart';
import 'package:dhulia/core/routing/locale_controller.dart';

class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);
    final localeState = ref.watch(localeControllerProvider);
    final signingIn = ref.watch(authControllerProvider.select((s) => s.isLoading));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dhulia',
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
          ),
        ),
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LanguagePill(
                code: 'as',
                label: l10n.languageAssamese,
                isSelected: localeState.locale?.languageCode == 'as',
                onTap: () => ref.read(localeControllerProvider.notifier).setLocale(const Locale('as')),
              ),
              const SizedBox(width: 4),
              _LanguagePill(
                code: 'hi',
                label: l10n.languageHindi,
                isSelected: localeState.locale?.languageCode == 'hi',
                onTap: () => ref.read(localeControllerProvider.notifier).setLocale(const Locale('hi')),
              ),
              const SizedBox(width: 4),
              _LanguagePill(
                code: 'en',
                label: l10n.languageEnglish,
                isSelected: localeState.locale?.languageCode == 'en',
                onTap: () => ref.read(localeControllerProvider.notifier).setLocale(const Locale('en')),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenSide),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const GamosaBand(),
              const SizedBox(height: AppSpacing.appBarBottom),
              Text(
                l10n.signInTitle,
                style: TextStyle(
                  fontFamily: AppFonts.heading,
                  fontSize: AppTextSizes.headline_md,
                  fontWeight: FontWeight.w700,
                  color: AppColors.redDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.signInSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: AppTextSizes.body,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: signingIn ? null : () async {
                  ref.read(authControllerProvider.notifier).signInWithGoogle();
                },
                child: signingIn
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Sign in with Google'),
              ),
              const SizedBox(height: 16),
              if (authState.isSignedIn)
                FilledButton(
                  onPressed: () => context.go(AppRoutes.home),
                  child: Text(l10n.continueButton),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.code,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.chip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.red : AppColors.paper,
          border: Border.all(
            color: isSelected ? AppColors.red : AppColors.line,
            width: 1,
          ),
          borderRadius: AppRadii.chip,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium!.copyWith(
            fontSize: AppTextSizes.chip,
            color: isSelected ? AppColors.paper : AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
