import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.isFullWidth = false,
    this.minWidth,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final bool isFullWidth;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final buttonChild = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onPrimary),
            ),
          )
        : child;

    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size(minWidth ?? (isFullWidth ? double.infinity : AppSpacing.minTapTarget), AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: theme.textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.primaryButton),
      ),
      child: buttonChild,
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.isFullWidth = false,
    this.minWidth,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final bool isFullWidth;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final buttonChild = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.secondary),
            ),
          )
        : child;

    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(minWidth ?? (isFullWidth ? double.infinity : AppSpacing.minTapTarget), AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: theme.textTheme.labelLarge!.copyWith(
          color: theme.colorScheme.secondary,
          fontWeight: FontWeight.w600,
        ),
        side: AppBorders.river,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
      ),
      child: buttonChild,
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class QuietButton extends StatelessWidget {
  const QuietButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isFullWidth = false,
    this.minWidth,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isFullWidth;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(minWidth ?? (isFullWidth ? double.infinity : AppSpacing.minTapTarget), AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: theme.textTheme.labelMedium!.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w500,
        ),
        side: BorderSide(color: AppColors.line, width: 1),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
      ),
      child: child,
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class OnDarkButton extends StatelessWidget {
  const OnDarkButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isFullWidth = false,
    this.minWidth,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isFullWidth;
  final double? minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(minWidth ?? (isFullWidth ? double.infinity : AppSpacing.minTapTarget), AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: theme.textTheme.labelSmall!.copyWith(
          color: AppColors.paper,
          fontWeight: FontWeight.w600,
          fontSize: AppTextSizes.toast,
        ),
        side: BorderSide(color: AppColors.paper, width: 1),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
      ),
      child: child,
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}

class SmallPrimaryButton extends StatelessWidget {
  const SmallPrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final buttonChild = isLoading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onPrimary),
            ),
          )
        : child;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: theme.textTheme.labelLarge!.copyWith(
          fontSize: AppTextSizes.buttonSmall,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.primaryButton),
      ),
      child: buttonChild,
    );
  }
}

class SmallSecondaryButton extends StatelessWidget {
  const SmallSecondaryButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: theme.textTheme.labelLarge!.copyWith(
          fontSize: AppTextSizes.buttonSmall,
          color: theme.colorScheme.secondary,
          fontWeight: FontWeight.w600,
        ),
        side: AppBorders.river,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
      ),
      child: child,
    );
  }
}

class SmallQuietButton extends StatelessWidget {
  const SmallQuietButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSpacing.minTapTarget, AppSpacing.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        textStyle: theme.textTheme.labelMedium!.copyWith(
          fontSize: AppTextSizes.buttonSmall,
          color: AppColors.muted,
          fontWeight: FontWeight.w500,
        ),
        side: BorderSide(color: AppColors.line, width: 1),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.secondaryButton),
      ),
      child: child,
    );
  }
}
