import 'package:flutter/material.dart';

import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/core/theme/app_tokens.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          const GamosaBand(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.music_note_rounded,
                    size: 72,
                    color: AppColors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.appName,
                    style: TextStyle(
                      fontFamily: AppFonts.heading,
                      fontSize: AppTextSizes.wordmark,
                      fontWeight: FontWeight.bold,
                      height: AppLineHeights.display_lg,
                      color: AppColors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
