import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class GamosaBand extends StatelessWidget {
  const GamosaBand({super.key, this.height = 9});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: _GamosaBandPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _GamosaBandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.red;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    const tileSize = 9.0;
    const diamondSize = 3.0;

    final diamondPaint = Paint()..color = AppColors.paper;

    for (double x = -tileSize; x < size.width + tileSize; x += tileSize) {
      for (double y = -tileSize; y < size.height + tileSize; y += tileSize) {
        final cx = x + tileSize / 2;
        final cy = y + tileSize / 2;

        final path = Path()
          ..moveTo(cx, cy - diamondSize / 2)
          ..lineTo(cx + diamondSize / 2, cy)
          ..lineTo(cx, cy + diamondSize / 2)
          ..lineTo(cx - diamondSize / 2, cy)
          ..close();

        canvas.drawPath(path, diamondPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
