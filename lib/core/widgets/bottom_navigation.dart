import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_tokens.dart';
import '../../core/routing/app_router.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../l10n/app_localizations.dart';

enum BottomNavVariant { customer, artist }

class AppBottomNavigation extends ConsumerWidget {
  const AppBottomNavigation({
    super.key,
    this.variant,
    this.currentIndex,
  });

  final BottomNavVariant? variant;
  final int? currentIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;

    String? location;
    try {
      location = GoRouterState.of(context).matchedLocation;
    } catch (_) {
      location = null;
    }

    final isArtistUser = user?.role == UserRole.artist;

    final activeVariant = variant ??
        ((isArtistUser ||
                location == AppRoutes.artistRequests ||
                location == AppRoutes.artistAvailability ||
                location == AppRoutes.artistProfileEditor)
            ? BottomNavVariant.artist
            : BottomNavVariant.customer);

    int activeIndex;
    if (currentIndex != null) {
      activeIndex = currentIndex!;
    } else {
      if (activeVariant == BottomNavVariant.customer) {
        if (location == AppRoutes.home) {
          activeIndex = 0;
        } else if (location == '/saved') {
          activeIndex = 1;
        } else if (location == AppRoutes.myBookings) {
          activeIndex = 2;
        } else if (location == AppRoutes.settings) {
          activeIndex = 3;
        } else {
          activeIndex = 0;
        }
      } else {
        if (location == AppRoutes.artistRequests) {
          activeIndex = 0;
        } else if (location == AppRoutes.artistAvailability) {
          activeIndex = 1;
        } else if (location == AppRoutes.artistProfileEditor) {
          activeIndex = 2;
        } else if (location == AppRoutes.settings) {
          activeIndex = 3;
        } else {
          activeIndex = 0;
        }
      }
    }

    final items = activeVariant == BottomNavVariant.customer
        ? [
            _NavItem(
              icon: Icons.search,
              label: l10n.homeTitle,
              route: AppRoutes.home,
            ),
            _NavItem(
              icon: Icons.favorite_border,
              selectedIcon: Icons.favorite,
              label: l10n.savedTitle,
              route: '/saved',
            ),
            _NavItem(
              icon: Icons.calendar_month_outlined,
              selectedIcon: Icons.calendar_month,
              label: l10n.myBookingsTitle,
              route: AppRoutes.myBookings,
            ),
            _NavItem(
              icon: Icons.person_outline,
              selectedIcon: Icons.person,
              label: l10n.settingsTitle,
              route: AppRoutes.settings,
            ),
          ]
        : [
            _NavItem(
              icon: Icons.mail_outline,
              selectedIcon: Icons.mail,
              label: l10n.artistRequestsTitle,
              route: AppRoutes.artistRequests,
            ),
            _NavItem(
              icon: Icons.calendar_today_outlined,
              selectedIcon: Icons.calendar_today,
              label: l10n.availabilityLabel,
              route: AppRoutes.artistAvailability,
            ),
            _NavItem(
              icon: Icons.person_outline,
              selectedIcon: Icons.person,
              label: 'My Profile',
              route: AppRoutes.artistProfileEditor,
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings,
              label: l10n.settingsTitle,
              route: AppRoutes.settings,
            ),
          ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border(top: AppBorders.line),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isSelected = index == activeIndex;

            return Expanded(
              child: InkWell(
                onTap: () {
                  if (!isSelected) {
                    context.go(item.route);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? (item.selectedIcon ?? item.icon) : item.icon,
                        size: 17,
                        color: isSelected ? AppColors.red : AppColors.muted,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        item.label,
                        style: theme.textTheme.labelSmall!.copyWith(
                          fontSize: AppTextSizes.bottomTabLabel,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppColors.red : AppColors.muted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    this.selectedIcon,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final String route;
}

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.variant,
    required this.currentIndex,
    required this.onTap,
  });

  final BottomNavVariant variant;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final items = variant == BottomNavVariant.customer
        ? [
            BottomNavigationBarItem(
              icon: const Icon(Icons.search, size: 17),
              activeIcon: const Icon(Icons.search, size: 17),
              label: l10n.homeTitle,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.favorite_border, size: 17),
              activeIcon: const Icon(Icons.favorite, size: 17),
              label: l10n.savedTitle,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined, size: 17),
              activeIcon: const Icon(Icons.calendar_month, size: 17),
              label: l10n.myBookingsTitle,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline, size: 17),
              activeIcon: const Icon(Icons.person, size: 17),
              label: l10n.settingsTitle,
            ),
          ]
        : [
            BottomNavigationBarItem(
              icon: const Icon(Icons.mail_outline, size: 17),
              activeIcon: const Icon(Icons.mail, size: 17),
              label: l10n.artistRequestsTitle,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_today_outlined, size: 17),
              activeIcon: const Icon(Icons.calendar_today, size: 17),
              label: l10n.availabilityLabel,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline, size: 17),
              activeIcon: const Icon(Icons.person, size: 17),
              label: 'My Profile',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined, size: 17),
              activeIcon: const Icon(Icons.settings, size: 17),
              label: l10n.settingsTitle,
            ),
          ];

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: items,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.paper,
      selectedItemColor: AppColors.red,
      unselectedItemColor: AppColors.muted,
      selectedLabelStyle: theme.textTheme.labelSmall!.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: AppTextSizes.bottomTabLabel,
      ),
      unselectedLabelStyle: theme.textTheme.labelSmall!.copyWith(
        fontWeight: FontWeight.w400,
        fontSize: AppTextSizes.bottomTabLabel,
      ),
      elevation: AppElevations.none,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      landscapeLayout: BottomNavigationBarLandscapeLayout.spread,
    );
  }
}
