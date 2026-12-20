import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/core/widgets/language_pills.dart';
import 'package:dhulia/core/theme/app_tokens.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  final _nameController = TextEditingController();
  UserRole? _selectedRole;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).validationNameRequired)),
      );
      return;
    }
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).roleRequired)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateNameAndRole(name, _selectedRole!);

      if (!mounted) return;
      final updated = ref.read(authControllerProvider).user;
      if (updated?.phone.isEmpty ?? true) {
        context.go(AppRoutes.phoneEntry);
      } else {
        context.go(AppRoutes.home);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).errorUnknown)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: const [LanguagePills()],
        flexibleSpace: Container(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenSide),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GamosaBand(),
              const SizedBox(height: AppSpacing.appBarBottom),
              Text(
                l10n.roleSelectionTitle,
                style: TextStyle(
                  fontFamily: AppFonts.heading,
                  fontSize: AppTextSizes.screenTitle,
                  fontWeight: FontWeight.bold,
                  height: AppLineHeights.screenTitle,
                  color: AppColors.redDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.roleSelectionSubtitle,
                style: const TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: AppTextSizes.body,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('name_field'),
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.nameLabel,
                  hintText: l10n.nameHint,
                  border: OutlineInputBorder(
                    borderSide: AppBorders.line,
                    borderRadius: AppRadii.formField,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: AppBorders.line,
                    borderRadius: AppRadii.formField,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: AppBorders.river,
                    borderRadius: AppRadii.formField,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              RadioGroup<UserRole>(
                groupValue: _selectedRole,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
                child: Column(
                  children: _roleOptions(l10n).map(
                    (o) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: RadioListTile<UserRole>(
                        key: Key('role_${o.role.value}'),
                        value: o.role,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        title: Text(
                          o.label,
                          style: const TextStyle(
                            fontSize: AppTextSizes.body,
                            fontFamily: AppFonts.body,
                          ),
                        ),
                      ),
                    ),
                  ).toList(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('continue_button'),
                onPressed: _saving ? null : _continue,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.continueButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_RoleOption> _roleOptions(AppLocalizations l10n) {
    return [
      _RoleOption(UserRole.customer, l10n.roleCustomer),
      _RoleOption(UserRole.artist, l10n.roleArtist),
    ];
  }
}

class _RoleOption {
  const _RoleOption(this.role, this.label);
  final UserRole role;
  final String label;
}
