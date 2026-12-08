import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 15});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.river,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.check,
          size: size * 0.67,
          color: AppColors.paper,
        ),
      ),
    );
  }
}

class RatingText extends StatelessWidget {
  const RatingText({
    super.key,
    required this.rating,
    required this.count,
    this.showStar = true,
  });

  final double rating;
  final int count;
  final bool showStar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final children = <Widget>[];

    if (showStar) {
      children.add(
        Icon(
          Icons.star_rounded,
          size: AppTextSizes.rating,
          color: AppColors.gold,
        ),
      );
      children.add(const SizedBox(width: 4));
    }

    children.add(
      Text(
        '${rating.toStringAsFixed(1)} ($count)',
        style: theme.textTheme.bodyMedium!.copyWith(
          fontSize: AppTextSizes.rating,
          color: AppColors.ink,
          fontWeight: FontWeight.w500,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.prefix = 'From ',
    this.suffix = ' per event',
  });

  final int price;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      '$prefix₹${price.toString()}$suffix',
      style: theme.textTheme.bodyMedium!.copyWith(
        fontSize: AppTextSizes.price,
        fontWeight: FontWeight.w600,
        color: AppColors.redDark,
      ),
    );
  }
}
