import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _signingIn = false;

  Future<void> _signIn() async {
    setState(() => _signingIn = true);
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (!mounted) return;
      // The auth controller updates state once the Firebase user resolves;
      // routing then sends the user to role selection or Home.
    } on AppError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.localizedMessage(AppLocalizations.of(context)))),
      );
    } catch (error) {
      if (!mounted) return;
      final appError = mapFirebaseException(error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(appError.localizedMessage(AppLocalizations.of(context)))),
      );
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.signInTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.signInTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.signInSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              FilledButton(
                key: const Key('sign_in_google_button'),
                onPressed: _signingIn ? null : _signIn,
                child: _signingIn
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
                  key: const Key('sign_in_continue_button'),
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
