import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../models/fleet_models.dart';
import '../providers/fleet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/brand_mark.dart';
import 'alerts_screen.dart';
import 'dashboard_screen.dart';
import 'fuel_entry_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'vehicle_details_screen.dart';
import 'vehicle_list_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const items = [
    NavItem('Dashboard', Iconsax.element_3),
    NavItem('Vehicles', Iconsax.truck_fast),
    NavItem('Details', Iconsax.chart_2),
    NavItem('Fuel Entry', Iconsax.gas_station),
    NavItem('Alerts', Iconsax.warning_2),
    NavItem('Reports', Iconsax.diagram),
    NavItem('Settings', Iconsax.setting_2),
  ];

  static const mobileItems = [
    NavItem('Dashboard', Iconsax.element_3),
    NavItem('Vehicles', Iconsax.truck_fast),
    NavItem('Fuel', Iconsax.gas_station),
    NavItem('Alerts', Iconsax.warning_2),
    NavItem('Reports', Iconsax.diagram),
  ];

  static const mobileIndexes = [0, 1, 3, 4, 5];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    final isMobile = Responsive.isMobile(context);
    final screens = [
      const DashboardScreen(),
      const VehicleListScreen(),
      const VehicleDetailsScreen(),
      const FuelEntryScreen(),
      const AlertsScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      extendBody: isMobile,
      appBar: isMobile
          ? AppBar(
              titleSpacing: 18,
              backgroundColor: Theme.of(
                context,
              ).scaffoldBackgroundColor.withValues(alpha: .86),
              surfaceTintColor: Colors.transparent,
              title: const BrandMark(),
              actions: [
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () => provider.selectTab(6),
                  icon: const Icon(Iconsax.setting_2),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkGradient
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF7FAFF), Color(0xFFEFF5FC), Colors.white],
                ),
        ),
        child: Row(
          children: [
            if (!isMobile) const _Sidebar(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(.025, .015),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(provider.selectedIndex),
                  child: screens[provider.selectedIndex],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isMobile ? const _FloatingBottomNav() : null,
    );
  }
}

class _FloatingBottomNav extends StatelessWidget {
  const _FloatingBottomNav();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    final active = AppShell.mobileIndexes.contains(provider.selectedIndex)
        ? AppShell.mobileIndexes.indexOf(provider.selectedIndex)
        : 0;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: .08)
                  : Colors.white.withValues(alpha: .76),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: .50)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: .20),
                  blurRadius: 36,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < AppShell.mobileItems.length; i++)
                  Expanded(
                    child: _BottomNavItem(
                      item: AppShell.mobileItems[i],
                      selected: i == active,
                      onTap: () =>
                          provider.selectTab(AppShell.mobileIndexes[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 56,
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.electricBlue.withValues(alpha: .36),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  item.icon,
                  size: 21,
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      width: Responsive.isTablet(context) ? 88 : 280,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkGradient
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: .92),
                  AppColors.blueSoft.withValues(alpha: .56),
                ],
              ),
        border: Border(
          right: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: .08),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BrandMark(compact: Responsive.isTablet(context)),
          const SizedBox(height: 34),
          for (var i = 0; i < AppShell.items.length; i++)
            _NavTile(
              item: AppShell.items[i],
              selected: provider.selectedIndex == i,
              compact: Responsive.isTablet(context),
              onTap: () => provider.selectTab(i),
            ),
          const Spacer(),
          if (!Responsive.isTablet(context))
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.blue.withValues(alpha: .16),
                    AppColors.electricBlue.withValues(alpha: .08),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.blue.withValues(alpha: .14),
                ),
              ),
              child: const Text(
                'Live demo mode\nStatic local data only',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.blue,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              gradient: selected ? AppColors.primaryGradient : null,
              borderRadius: BorderRadius.circular(16),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.electricBlue.withValues(alpha: .24),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: compact
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  item.icon,
                  color: selected ? Colors.white : AppColors.muted,
                  size: 22,
                ),
                if (!compact) ...[
                  const SizedBox(width: 12),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.muted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
