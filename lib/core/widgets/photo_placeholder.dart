import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({
    super.key,
    required this.category,
    this.width,
    this.height,
    this.borderRadius,
    this.gradientIndex,
  });

  final String category;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final int? gradientIndex;

  static const Map<String, IconData> _categoryIcons = {
    'categoryBihuDancer': Icons.people,
    'categoryBihuTroupe': Icons.people,
    'categoryDhulia': Icons.music_note,
    'categoryDhol': Icons.music_note,
    'categoryPepaPlayer': Icons.music_note,
    'categoryGogona': Icons.music_note,
    'categoryToka': Icons.music_note,
    'categoryBand': Icons.music_note,
    'categoryOther': Icons.person,
  };

  @override
  Widget build(BuildContext context) {
    final icon = _categoryIcons[category] ?? Icons.person;
    final radius = borderRadius ?? AppRadii.photoPlaceholder;
    final gradient = gradientIndex != null && gradientIndex! < AppGradients.photoPlaceholders.length
        ? AppGradients.photoPlaceholders[gradientIndex!]
        : AppGradients.photoPlaceholders[category.hashCode % AppGradients.photoPlaceholders.length];

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: radius,
      ),
      child: Center(
        child: Icon(
          icon,
          size: (width != null && height != null)
              ? (width! < height! ? width! * 0.35 : height! * 0.35)
              : 32,
          color: AppColors.paper.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}

class HeroPhotoPlaceholder extends StatelessWidget {
  const HeroPhotoPlaceholder({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: AppGradients.heroPlaceholder,
        borderRadius: BorderRadius.circular(0),
      ),
      child: Center(
        child: Icon(
          Icons.music_note,
          size: (width != null && height != null)
              ? (width! < height! ? width! * 0.25 : height! * 0.25)
              : 64,
        color: AppColors.paper.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}
