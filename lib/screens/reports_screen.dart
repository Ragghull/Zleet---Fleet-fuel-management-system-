import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../data/dummy_data.dart';
import '../providers/fleet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/chart_cards.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    final stacked = MediaQuery.sizeOf(context).width < 1050;
    final totalFuel = provider.totalFuelConsumed;
    final totalCost = provider.entries.fold<double>(0, (s, e) => s + e.cost);
    final baseCost = 311000.0; // dummy baseline ₹3.11L
    final displayCost = baseCost + totalCost;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 18 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Reports & Analytics',
              subtitle:
                  'Monthly consumption, vehicle-wise performance, and cost efficiency insights.',
            ),
            const SizedBox(height: 22),
            GridView.count(
              crossAxisCount: Responsive.isDesktop(context)
                  ? 4
                  : (Responsive.isTablet(context) ? 2 : 1),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: Responsive.isMobile(context) ? 1.9 : 1.2,
              children: [
                StatCard(
                  title: 'Monthly Fuel',
                  value: '${totalFuel.toStringAsFixed(0)} L',
                  subtitle: '+6.0% vs last month',
                  icon: Iconsax.gas_station,
                  color: AppColors.blue,
                ),
                StatCard(
                  title: 'Fuel Cost',
                  value: '₹${(displayCost / 1000).toStringAsFixed(1)}K',
                  subtitle: 'Projected month end',
                  icon: Iconsax.wallet_3,
                  color: const Color(0xFF6D5DFD),
                ),
                const StatCard(
                  title: 'Best Vehicle',
                  value: '13.8 km/l',
                  subtitle: 'TN 09 BF 4821',
                  icon: Iconsax.award,
                  color: AppColors.green,
                ),
                const StatCard(
                  title: 'Savings Scope',
                  value: '₹42K',
                  subtitle: 'Idle burn reduction',
                  icon: Iconsax.trend_up,
                  color: AppColors.amber,
                ),
              ],
            ),
            const SizedBox(height: 22),
            stacked
                ? Column(
                    children: [
                      LineChartCard(
                        title: 'Monthly Fuel Usage',
                        values: provider.weeklyFuelValues,
                      ),
                      const SizedBox(height: 18),
                      const PieChartCard(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: LineChartCard(
                          title: 'Monthly Fuel Usage',
                          values: provider.weeklyFuelValues,
                        ),
                      ),
                      const SizedBox(width: 18),
                      const Expanded(child: PieChartCard()),
                    ],
                  ),
            const SizedBox(height: 22),
            stacked
                ? Column(
                    children: [
                      const BarChartCard(
                        title: 'Vehicle-wise Consumption',
                        values: DummyData.vehicleFuel,
                      ),
                      const SizedBox(height: 18),
                      _InsightsCard(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        flex: 2,
                        child: BarChartCard(
                          title: 'Vehicle-wise Consumption',
                          values: DummyData.vehicleFuel,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(child: _InsightsCard()),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _InsightsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Idle Optimization',
        'Reduce depot idle time by 18% to save 126 L/month.',
      ),
      (
        'Route Efficiency',
        'Pune and Ahmedabad routes show the best fuel predictability.',
      ),
      (
        'Refill Pattern',
        'Three vehicles refill below reserve level more than twice weekly.',
      ),
      (
        'Maintenance Signal',
        'DL 01 CT 9067 efficiency fell 11% after last service window.',
      ),
    ];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fuel Consumption Insights',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Iconsax.flash_1, color: AppColors.blue, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$1,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$2,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
