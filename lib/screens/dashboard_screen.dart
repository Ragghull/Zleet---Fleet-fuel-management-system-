import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../data/dummy_data.dart';
import '../providers/fleet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/alert_card.dart';
import '../widgets/chart_cards.dart';
import '../widgets/glass_card.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/vehicle_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    final columns = Responsive.isDesktop(context)
        ? 5
        : (Responsive.isTablet(context) ? 2 : 1);

    return _Page(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Zleet Command Center',
            subtitle:
                'Real-time styled visibility into fuel, movement, alerts, and operating health.',
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: Responsive.isMobile(context)
                ? 1.55
                : (Responsive.isTablet(context) ? 1.35 : .92),
            children: [
              StatCard(
                title: 'Total Vehicles',
                value: '${provider.totalVehicles}',
                subtitle: '+2 added this month',
                icon: Iconsax.truck,
                color: AppColors.blue,
              ),
              StatCard(
                title: 'Vehicles Running',
                value: '${provider.runningVehicles}',
                subtitle: 'Live route activity',
                icon: Iconsax.flash_1,
                color: AppColors.green,
              ),
              StatCard(
                title: 'Vehicles Stopped',
                value: '${provider.stoppedVehicles}',
                subtitle: 'At depots or stations',
                icon: Iconsax.pause,
                color: AppColors.red,
              ),
              StatCard(
                title: 'Fuel Consumed',
                value: '${provider.totalFuelConsumed.toStringAsFixed(0)} L',
                subtitle: 'This week',
                icon: Iconsax.gas_station,
                color: const Color(0xFF6D5DFD),
              ),
              StatCard(
                title: 'Alerts',
                value: '${provider.alertCount}',
                subtitle: 'Needs attention',
                icon: Iconsax.warning_2,
                color: AppColors.amber,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SearchFilterBar(),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 980;
              if (stacked) {
                return Column(
                  children: [
                    LineChartCard(
                      title: 'Fuel Usage Trend',
                      values: provider.weeklyFuelValues,
                    ),
                    const SizedBox(height: 18),
                    _ActivitySummary(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: LineChartCard(
                      title: 'Fuel Usage Trend',
                      values: provider.weeklyFuelValues,
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(child: _ActivitySummary()),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 1020;
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Vehicle Activity Timeline'),
                    const SizedBox(height: 14),
                    for (final vehicle in provider.vehicles.take(3)) ...[
                      VehicleCard(
                        vehicle: vehicle,
                        onTap: () => provider.selectVehicle(vehicle),
                      ),
                      const SizedBox(height: 14),
                    ],
                    for (final alert in DummyData.alerts.take(2)) ...[
                      AlertCard(alert: alert),
                      const SizedBox(height: 14),
                    ],
                    _TransactionsCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(title: 'Vehicle Activity Timeline'),
                        const SizedBox(height: 14),
                        for (final vehicle in provider.vehicles.take(3)) ...[
                          VehicleCard(
                            vehicle: vehicle,
                            onTap: () => provider.selectVehicle(vehicle),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      children: [
                        for (final alert in DummyData.alerts.take(2)) ...[
                          AlertCard(alert: alert),
                          const SizedBox(height: 14),
                        ],
                        _TransactionsCard(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActivitySummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Operations',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 20),
          _Row(label: 'Route adherence', value: '94%', color: AppColors.green),
          _Row(
            label: 'Avg fuel economy',
            value: '9.8 km/l',
            color: AppColors.blue,
          ),
          _Row(label: 'Idle burn today', value: '42 L', color: AppColors.amber),
          _Row(label: 'Anomaly score', value: 'Low', color: AppColors.green),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _TransactionsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Fuel Transactions',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          for (final log in DummyData.fuelLogs.take(4))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                log.vehicleNumber,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(log.station),
              trailing: Text(
                '${log.amount.toStringAsFixed(0)} L',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.blue,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 18 : 28),
        child: child,
      ),
    );
  }
}
