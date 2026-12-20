import 'package:flutter/material.dart';

class AppColors {
  static const Color red = Color(0xFFA8142B);
  static const Color redDark = Color(0xFF7D0E20);
  static const Color ink = Color(0xFF1D1A1A);
  static const Color muted = Color(0xFF6F6764);
  static const Color bone = Color(0xFFFBFAF7);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFE6E0D8);
  static const Color river = Color(0xFF0F4448);
  static const Color riverTint = Color(0xFFDCEBE8);
  static const Color infoTint = Color(0xFFEEF5F3);
  static const Color sand = Color(0xFFF1ECE4);
  static const Color gold = Color(0xFFC8962C);
  static const Color amber = Color(0xFFFFF1D0);
  static const Color amberText = Color(0xFF5B4200);
  static const Color amberLine = Color(0xFFECD9A2);
  static const Color struck = Color(0xFFF4EFE9);
  static const Color struckText = Color(0xFFB4AAA2);
  static const Color dashed = Color(0xFFB9AFA5);

  static const List<Color> placeholderGradients1 = [
    Color(0xFFF4C95D),
    Color(0xFFC8512C),
  ];
  static const List<Color> placeholderGradients2 = [
    Color(0xFF7FC1B6),
    Color(0xFF0F4448),
  ];
  static const List<Color> placeholderGradients3 = [
    Color(0xFFE9A0B0),
    Color(0xFF7D0E20),
  ];
  static const List<Color> heroPlaceholderGradient = [
    Color(0xFFF4C95D),
    Color(0xFFC8512C),
    Color(0xFF7D0E20),
  ];
}

class AppRadii {
  static const BorderRadius xs = BorderRadius.all(Radius.circular(4));
  static const BorderRadius sm = BorderRadius.all(Radius.circular(6));
  static const BorderRadius defaultRadius = BorderRadius.all(Radius.circular(10));
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(14));
  static const BorderRadius xl = BorderRadius.all(Radius.circular(22));
  static const BorderRadius full = BorderRadius.all(Radius.circular(9999));

  static const BorderRadius card = BorderRadius.only(
    topLeft: Radius.circular(14),
    topRight: Radius.circular(14),
    bottomRight: Radius.circular(14),
    bottomLeft: Radius.circular(4),
  );

  static const BorderRadius cardPhoto = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(4),
    bottomLeft: Radius.circular(10),
  );

  static const BorderRadius primaryButton = BorderRadius.only(
    topLeft: Radius.circular(12),
    topRight: Radius.circular(12),
    bottomRight: Radius.circular(12),
    bottomLeft: Radius.circular(3),
  );

  static const BorderRadius secondaryButton = BorderRadius.all(Radius.circular(12));

  static const BorderRadius chip = BorderRadius.all(Radius.circular(15));
  static const BorderRadius badge = BorderRadius.all(Radius.circular(8));
  static const BorderRadius counter = BorderRadius.all(Radius.circular(11));

  static const BorderRadius searchField = BorderRadius.all(Radius.circular(22));
  static const BorderRadius formField = BorderRadius.all(Radius.circular(10));
  static const BorderRadius infoBox = BorderRadius.all(Radius.circular(12));
  static const BorderRadius tag = BorderRadius.all(Radius.circular(5));
  static const BorderRadius filterButton = BorderRadius.all(Radius.circular(6));
  static const BorderRadius toast = BorderRadius.all(Radius.circular(12));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(10));
  static const BorderRadius photoPlaceholder = BorderRadius.all(Radius.circular(10));
}

class AppSpacing {
  static const double screenSide = 14;
  static const double cardInnerMin = 10;
  static const double cardInnerMax = 12;
  static const double cardGap = 10;
  static const double chipGap = 6;
  static const double appBarHorizontal = 14;
  static const double appBarTop = 10;
  static const double appBarBottom = 4;
  static const double minTapTarget = 48;
}

class AppTextSizes {
  static const double displayLg = 30;
  static const double displayLgLineHeight = 36;
  static const double headlineLg = 24;
  static const double headlineLgLineHeight = 28;
  static const double headlineMd = 21;
  static const double headlineMdLineHeight = 26;
  static const double headlineSm = 20;
  static const double headlineSmLineHeight = 24;
  static const double titleMd = 16;
  static const double titleMdLineHeight = 20;
  static const double bodyMd = 16;
  static const double bodyMdLineHeight = 24;
  static const double bodySm = 15;
  static const double bodySmLineHeight = 21;
  static const double labelLg = 15;
  static const double labelLgLineHeight = 20;
  static const double labelMd = 14;
  static const double labelMdLineHeight = 18;
  static const double labelSm = 13;
  static const double labelSmLineHeight = 16;
  static const double wordmark = 30;
  static const double screenTitle = 20;
  static const double artistNameDetail = 21;
  static const double cardTitle = 15;
  static const double body = 14;
  static const double bodySmall = 13;
  static const double meta = 12;
  static const double tiny = 10;
  static const double tinySm = 11;
  static const double smLabel = 11.5;
  static const double chip = 12;
  static const double bottomTabLabel = 10.5;
  static const double button = 14;
  static const double buttonSmall = 12.5;
  static const double toast = 12.5;
  static const double rating = 13;
  static const double price = 13;
}

class AppLineHeights {
  static const double displayLg = 1.2;
  static const double headlineLg = 1.4;
  static const double headlineMd = 1.3;
  static const double headlineSm = 1.2;
  static const double titleMd = 1.2;
  static const double titleMg = 1.3;
  static const double screenTitle = 1.2;
  static const double body = 1.4;
  static const double bodySmall = 1.2;
}

class AppFonts {
  static const String display = 'Crimson Pro';
  static const String headline = 'Crimson Pro';
  static const String title = 'Lato';
  static const String body = 'Lato';
  static const String label = 'Lato';
  static const String bengali = 'Noto Sans Bengali';
  static const String devanagari = 'Noto Sans Devanagari';
  static const String heading = 'NotoSerif';
  static const String headingBengali = 'NotoSerifBengali';
  static const String headingDevanagari = 'NotoSerifDevanagari';
}

class AppGradients {
  static const LinearGradient gamosaBand = LinearGradient(
    colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
    stops: [0.38, 0.5, 0.62],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    transform: GradientRotation(0.785398), // 45 degrees
  );

  static const List<LinearGradient> photoPlaceholders = [
    LinearGradient(
      colors: [Color(0xFFF4C95D), Color(0xFFC8512C)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF7FC1B6), Color(0xFF0F4448)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFFE9A0B0), Color(0xFF7D0E20)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ];

  static const LinearGradient heroPlaceholder = LinearGradient(
    colors: [Color(0xFFF4C95D), Color(0xFFC8512C), Color(0xFF7D0E20)],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppBorders {
  static const BorderSide line = BorderSide(color: AppColors.line, width: 1);
  static const BorderSide river = BorderSide(color: AppColors.river, width: 1.5);
  static const BorderSide dashed = BorderSide(
    color: AppColors.dashed,
    width: 1,
    style: BorderStyle.solid,
  );
  static const BorderSide amberLine = BorderSide(color: AppColors.amberLine, width: 1);
  static const BorderSide verifiedBadge = BorderSide(color: AppColors.river, width: 0);
}

class AppShadows {
  static const List<BoxShadow> none = [];
}

class AppElevations {
  static const double none = 0;
}