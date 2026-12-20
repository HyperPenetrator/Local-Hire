import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/widgets/language_pills.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/core/theme/app_tokens.dart';

class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);
    final signingIn = ref.watch(authControllerProvider.select((s) => s.isLoading));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.screenSide,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            l10n.appName,
            style: TextStyle(
              fontFamily: AppFonts.heading,
              fontSize: AppTextSizes.wordmark,
              color: AppColors.red,
            ),
          ),
        ),
        actions: const [
          LanguagePills(),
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
                  fontSize: AppTextSizes.screenTitle,
                  fontWeight: FontWeight.w700,
                  height: AppLineHeights.screenTitle,
                  color: AppColors.redDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.signInSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.body,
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
                    : Text(l10n.signInWithGoogle),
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
