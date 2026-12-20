import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/core/theme/app_tokens.dart';

class LanguagePickerScreen extends ConsumerStatefulWidget {
  const LanguagePickerScreen({super.key});

  @override
  ConsumerState<LanguagePickerScreen> createState() =>
      _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends ConsumerState<LanguagePickerScreen> {
  late String _selected;
  late AppLocalizations l10n;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(localeControllerProvider).locale?.languageCode ?? 'en';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    l10n = AppLocalizations.of(context);
  }

  @override
  Widget build(BuildContext context) {
    final options = <_LangOption>[
      _LangOption('as', l10n.languageAssamese),
      _LangOption('hi', l10n.languageHindi),
      _LangOption('en', l10n.languageEnglish),
    ];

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
        actions: _buildLanguagePills(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.screenSide),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GamosaBand(),
              const SizedBox(height: AppSpacing.appBarBottom),
              Text(
                l10n.chooseLanguage,
                style: TextStyle(
                  fontFamily: AppFonts.heading,
                  fontSize: AppTextSizes.headlineSm,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: RadioGroup<String>(
                  groupValue: _selected,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selected = value);
                    }
                  },
                  child: ListView(
                    children: options
                        .map(
                          (o) => Card(
                            margin: const EdgeInsets.symmetric(
                              vertical: 6,
                            ),
                            child: RadioListTile<String>(
                              key: Key('language_${o.code}'),
                              value: o.code,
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
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('continue_button'),
                onPressed: () async {
                  await ref
                      .read(localeControllerProvider.notifier)
                      .setLocale(Locale(_selected));
                  if (context.mounted) {
                    context.go(AppRoutes.home);
                  }
                },
                child: Text(l10n.continueButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildLanguagePills() {
    final isSelected = {
      'as': _selected == 'as',
      'hi': _selected == 'hi',
      'en': _selected == 'en',
    };

    return [
      _LanguagePill(
        label: l10n.languageAssamese,
        isSelected: isSelected['as'] ?? false,
        onTap: () => setState(() => _selected = 'as'),
      ),
      _LanguagePill(
        label: l10n.languageHindi,
        isSelected: isSelected['hi'] ?? false,
        onTap: () => setState(() => _selected = 'hi'),
      ),
      _LanguagePill(
        label: l10n.languageEnglish,
        isSelected: isSelected['en'] ?? false,
        onTap: () => setState(() => _selected = 'en'),
      ),
    ];
  }
}

class _LanguagePill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguagePill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: AppTextSizes.chip,
            color: isSelected ? AppColors.paper : AppColors.muted,
            fontFamily: AppFonts.body,
          ),
        ),
        selected: isSelected,
        selectedColor: AppColors.red,
        disabledColor: AppColors.paper,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.chip,
          side: BorderSide(
            color: isSelected ? Colors.transparent : AppColors.line,
            width: 1,
          ),
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _LangOption {
  const _LangOption(this.code, this.label);
  final String code;
  final String label;
}
