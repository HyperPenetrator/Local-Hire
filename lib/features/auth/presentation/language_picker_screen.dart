import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class LanguagePickerScreen extends ConsumerStatefulWidget {
  const LanguagePickerScreen({super.key});

  @override
  ConsumerState<LanguagePickerScreen> createState() =>
      _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends ConsumerState<LanguagePickerScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(localeControllerProvider).locale?.languageCode ?? 'en';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = <_LangOption>[
      const _LangOption('as', 'অসমীয়া'),
      const _LangOption('hi', 'हिंदी'),
      const _LangOption('en', 'English'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.chooseLanguage,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: options
                      .map(
                        (o) => Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: RadioListTile<String>(
                            key: Key('language_${o.code}'),
                            value: o.code,
                            groupValue: _selected,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selected = value);
                              }
                            },
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            title: Text(
                              o.label,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      )
                      .toList(),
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
}

class _LangOption {
  const _LangOption(this.code, this.label);
  final String code;
  final String label;
}
