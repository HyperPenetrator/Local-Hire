import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dhulia/core/config/app_config.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/core/widgets/bottom_navigation.dart';
import 'package:dhulia/features/admin/presentation/admin_providers.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart'
    show authControllerProvider, accountDeletionServiceProvider;
import 'package:dhulia/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _deleting = false;

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).settingsSignOut),
        content: Text(AppLocalizations.of(context).settingsSignOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context).settingsSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (context.mounted) context.go(AppRoutes.signIn);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsDeleteAccount),
        content: Text(l10n.settingsDeleteAccountConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.settingsDeleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _deleting = true);
    try {
      await ref.read(accountDeletionServiceProvider).deleteAccount();
      if (context.mounted) context.go(AppRoutes.signIn);
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.code == 'requires-recent-login'
                  ? l10n.settingsDeleteAccountRecentLogin
                  : l10n.errorUnknown,
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorUnknown)),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _openSupport(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (!AppConfig.supportConfigured) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.supportNotConfigured)),
        );
      }
      return;
    }
    try {
      final url = AppConfig.whatsappUrl(
        message: l10n.supportWhatsAppMessage,
      );
      await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorUnknown)),
        );
      }
    }
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (!AppConfig.privacyPolicyConfigured) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.privacyPolicyNotConfigured)),
        );
      }
      return;
    }
    try {
      await launchUrl(Uri.parse(AppConfig.privacyPolicyUrl),
          mode: LaunchMode.platformDefault);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorUnknown)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.settingsTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(l10n.settingsLanguage),
                subtitle: Text(user?.language ?? ''),
                onTap: () {
                  final codes = {
                    'as': l10n.languageAssamese,
                    'hi': l10n.languageHindi,
                    'en': l10n.languageEnglish,
                  };
                  showDialog<String>(
                    context: context,
                    builder: (dialogContext) => SimpleDialog(
                      title: Text(l10n.settingsLanguage),
                      children: codes.entries.map((entry) {
                        return SimpleDialogOption(
                          onPressed: () {
                            Navigator.pop(dialogContext, entry.key);
                          },
                          child: Text(entry.value),
                        );
                      }).toList(),
                    ),
                  ).then((code) async {
                    if (code == null) return;
                    await ref
                        .read(localeControllerProvider.notifier)
                        .setLocale(Locale(code));
                    if (mounted) setState(() {});
                  });
                },
              ),
              if (isAdmin) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings),
                  title: Text(l10n.settingsAdmin),
                  onTap: () => context.push(AppRoutes.admin),
                ),
              ],
              const Divider(),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.support),
                title: Text(l10n.supportTitle),
                subtitle: Text(AppConfig.supportConfigured
                    ? l10n.supportConfiguredSubtitle
                    : l10n.supportNotConfigured),
                onTap: () => _openSupport(context),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip),
                title: Text(l10n.privacyPolicyTitle),
                subtitle: Text(AppConfig.privacyPolicyConfigured
                    ? AppConfig.privacyPolicyUrl
                    : l10n.privacyPolicyNotConfigured),
                onTap: () => _openPrivacyPolicy(context),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.appVersionTitle),
                subtitle: Text(AppConfig.appVersion),
              ),
              const Divider(),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('settings_sign_out_button'),
                onPressed: () => _signOut(context),
                child: Text(l10n.settingsSignOut),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('settings_delete_account_button'),
                onPressed: _deleting ? null : () => _deleteAccount(context),
                child: _deleting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.settingsDeleteAccount),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}
