import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: AppRadii.chip,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.river : AppColors.paper,
          border: Border.all(
            color: isSelected ? AppColors.river : AppColors.line,
            width: 1,
          ),
          borderRadius: AppRadii.chip,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium!.copyWith(
            fontSize: AppTextSizes.chip,
            color: isSelected ? AppColors.paper : (enabled ? AppColors.ink : AppColors.muted),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.filterButton,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.dashed,
            width: 1,
          ),
          borderRadius: AppRadii.filterButton,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium!.copyWith(
            fontSize: AppTextSizes.chip,
            color: AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

enum StatusPillVariant {
  amber,
  riverTint,
  sand,
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.variant,
    this.icon,
  });

  final String label;
  final StatusPillVariant variant;
  final IconData? icon;

  Color get _backgroundColor {
    switch (variant) {
      case StatusPillVariant.amber:
        return AppColors.amber;
      case StatusPillVariant.riverTint:
        return AppColors.riverTint;
      case StatusPillVariant.sand:
        return AppColors.sand;
    }
  }

  Color get _textColor {
    switch (variant) {
      case StatusPillVariant.amber:
        return AppColors.amberText;
      case StatusPillVariant.riverTint:
        return AppColors.river;
      case StatusPillVariant.sand:
        return AppColors.muted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: AppRadii.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: _textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium!.copyWith(
              fontSize: 11,
              color: _textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusPillAmber extends StatelessWidget {
  const StatusPillAmber({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  Color get _backgroundColor => AppColors.amber;
  Color get _textColor => AppColors.amberText;

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: label,
      variant: StatusPillVariant.amber,
      icon: icon,
    );
  }
}

class StatusPillRiverTint extends StatelessWidget {
  const StatusPillRiverTint({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  Color get _backgroundColor => AppColors.riverTint;
  Color get _textColor => AppColors.river;

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: label,
      variant: StatusPillVariant.riverTint,
      icon: icon,
    );
  }
}

class StatusPillSand extends StatelessWidget {
  const StatusPillSand({
    super.key,
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  Color get _backgroundColor => AppColors.sand;
  Color get _textColor => AppColors.muted;

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: label,
      variant: StatusPillVariant.sand,
      icon: icon,
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: theme.textTheme.bodyMedium!.copyWith(color: AppColors.muted),
        prefixIcon: Icon(Icons.search, color: AppColors.muted, size: 20),
        suffixIcon: controller.text.isNotEmpty && onClear != null
            ? IconButton(
                icon: Icon(Icons.clear, color: AppColors.muted, size: 20),
                onPressed: onClear,
              )
            : null,
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: AppRadii.searchField,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.searchField,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.searchField,
          borderSide: AppBorders.river,
        ),
      ),
    );
  }
}