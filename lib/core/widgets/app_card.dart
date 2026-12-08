import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.border,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final BorderSide? border;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final card = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardInnerMax),
      decoration: BoxDecoration(
        color: color ?? AppColors.paper,
        borderRadius: AppRadii.card,
        border: Border.all(
          color: border?.color ?? AppColors.line,
          width: border?.width ?? 1,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      return Padding(
        padding: margin ??
            const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenSide,
              vertical: AppSpacing.cardGap / 2,
            ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.card,
            child: card,
          ),
        ),
      );
    }

    return Padding(
      padding: margin ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenSide,
            vertical: AppSpacing.cardGap / 2,
          ),
      child: card,
    );
  }
}

class AppCardPhoto extends StatelessWidget {
  const AppCardPhoto({
    super.key,
    required this.child,
    this.width = 76,
    this.height = 84,
  });

  final Widget child;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: AppRadii.cardPhoto,
        child: child,
      ),
    );
  }
}
