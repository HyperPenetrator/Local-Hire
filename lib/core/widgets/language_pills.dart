import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../../core/routing/locale_controller.dart';
import '../../l10n/app_localizations.dart';

class LanguagePills extends ConsumerWidget {
  const LanguagePills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeState = ref.watch(localeControllerProvider);
    final currentLocale = localeState.locale?.languageCode ?? 'en';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LanguagePill(
          code: 'as',
          label: l10n.languageAssamese,
          isSelected: currentLocale == 'as',
          onTap: () => ref.read(localeControllerProvider.notifier).setLocale(const Locale('as')),
        ),
        const SizedBox(width: 4),
        _LanguagePill(
          code: 'hi',
          label: l10n.languageHindi,
          isSelected: currentLocale == 'hi',
          onTap: () => ref.read(localeControllerProvider.notifier).setLocale(const Locale('hi')),
        ),
        const SizedBox(width: 4),
        _LanguagePill(
          code: 'en',
          label: l10n.languageEnglish,
          isSelected: currentLocale == 'en',
          onTap: () => ref.read(localeControllerProvider.notifier).setLocale(const Locale('en')),
        ),
      ],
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
    final theme = Theme.of(context);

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
          style: theme.textTheme.labelMedium!.copyWith(
            fontSize: AppTextSizes.chip,
            color: isSelected ? AppColors.paper : AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}