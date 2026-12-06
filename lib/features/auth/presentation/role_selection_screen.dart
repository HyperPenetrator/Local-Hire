import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';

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
        const SnackBar(content: Text('Please select a role')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).updateRole(_selectedRole!);
      // Update the name on the user document as well.
      final user = ref.read(authControllerProvider).user;
      if (user != null && user.name != name) {
        await ref.read(userRepositoryProvider).updateUser(
              uid: user.uid,
              data: {'name': name},
            );
      }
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
      appBar: AppBar(title: Text(l10n.roleSelectionTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.roleSelectionTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(l10n.roleSelectionSubtitle),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('name_field'),
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.nameLabel,
                  hintText: l10n.nameHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ..._roleOptions(l10n).map(
                (o) => Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                    child: RadioListTile<UserRole>(
                    key: Key('role_${o.role.value}'),
                    value: o.role,
                    groupValue: _selectedRole,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    title: Text(o.label, style: const TextStyle(fontSize: 18)),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedRole = value);
                      }
                    },
                  ),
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
