import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'buttons.dart';

class InfoBox extends StatelessWidget {
  const InfoBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(10),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.infoTint,
        borderRadius: AppRadii.infoBox,
        border: Border(
          left: BorderSide(color: AppColors.river, width: 3),
        ),
      ),
      child: child,
    );
  }
}

class ToastMessage extends StatelessWidget {
  const ToastMessage({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: AppRadii.toast,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: theme.textTheme.bodySmall!.copyWith(
              fontSize: AppTextSizes.toast,
              color: AppColors.paper,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 8),
            OnDarkButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
