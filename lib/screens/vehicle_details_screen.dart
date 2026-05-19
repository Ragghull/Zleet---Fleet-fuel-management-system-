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
import '../widgets/section_header.dart';
import '../widgets/status_chip.dart';

class VehicleDetailsScreen extends StatelessWidget {
  const VehicleDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<FleetProvider>().selectedVehicle;
    final stacked = MediaQuery.sizeOf(context).width < 1080;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 18 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: vehicle.number,
              subtitle: '${vehicle.vehicleType} • ${vehicle.location}',
            ),
            const SizedBox(height: 20),
            stacked
                ? Column(
                    children: [
                      const LineChartCard(
                        title: 'Vehicle Fuel Usage',
                        values: DummyData.weeklyFuel,
                      ),
                      const SizedBox(height: 18),
                      _InfoPanel(vehicleNumber: vehicle.number),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        flex: 2,
                        child: LineChartCard(
                          title: 'Vehicle Fuel Usage',
                          values: DummyData.weeklyFuel,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _InfoPanel(vehicleNumber: vehicle.number),
                      ),
                    ],
                  ),
            const SizedBox(height: 18),
            stacked
                ? Column(
                    children: [
                      _FuelHistoryTable(),
                      const SizedBox(height: 18),
                      _DriverTimeline(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _FuelHistoryTable()),
                      const SizedBox(width: 18),
                      Expanded(child: _DriverTimeline()),
                    ],
                  ),
            const SizedBox(height: 18),
            stacked
                ? Column(
                    children: [
                      const _MapPlaceholder(),
                      const SizedBox(height: 18),
                      Column(
                        children: [
                          for (final alert in DummyData.alerts.take(2)) ...[
                            AlertCard(alert: alert),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(flex: 2, child: _MapPlaceholder()),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          children: [
                            for (final alert in DummyData.alerts.take(2)) ...[
                              AlertCard(alert: alert),
                              const SizedBox(height: 14),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.vehicleNumber});
  final String vehicleNumber;

  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<FleetProvider>().selectedVehicle;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Vehicle Information',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              StatusChip.vehicle(vehicle.status),
            ],
          ),
          const SizedBox(height: 20),
          _Info(
            label: 'Fuel Level',
            value: '${vehicle.fuelLevel.toStringAsFixed(0)}%',
          ),
          _Info(label: 'Current Speed', value: '${vehicle.speed} km/h'),
          _Info(label: 'Efficiency', value: '${vehicle.efficiency} km/l'),
          _Info(label: 'Last Service', value: vehicle.lastService),
          _Info(label: 'Driver', value: vehicle.driver.name),
          _Info(label: 'Phone', value: vehicle.driver.phone),
          _Info(label: 'License', value: vehicle.driver.license),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _FuelHistoryTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fuel History',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingTextStyle: const TextStyle(fontWeight: FontWeight.w900),
              columns: const [
                DataColumn(label: Text('Vehicle')),
                DataColumn(label: Text('Litres')),
                DataColumn(label: Text('Cost')),
                DataColumn(label: Text('Station')),
              ],
              rows: [
                for (final log in DummyData.fuelLogs)
                  DataRow(
                    cells: [
                      DataCell(Text(log.vehicleNumber)),
                      DataCell(Text('${log.amount.toStringAsFixed(0)} L')),
                      DataCell(Text('₹${log.cost.toStringAsFixed(0)}')),
                      DataCell(Text(log.station)),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverTimeline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      'Engine started',
      'Entered assigned route',
      'Fuel checkpoint synced',
      'Depot ETA updated',
    ];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Timeline',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 18),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  const Icon(Iconsax.tick_circle, color: AppColors.green),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontWeight: FontWeight.w800),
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

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Container(
        height: 280,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFEAF3FF), Color(0xFFFFFFFF)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _RoutePainter())),
            const Positioned(
              left: 24,
              top: 24,
              child: Text(
                'Route Map Preview',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.charcoal,
                ),
              ),
            ),
            const Positioned(
              right: 24,
              bottom: 24,
              child: Icon(Iconsax.location, color: AppColors.blue, size: 42),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.blue.withValues(alpha: .08)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 42) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 42) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final route = Paint()
      ..color = AppColors.blue
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(34, size.height - 48)
      ..cubicTo(
        size.width * .2,
        size.height * .45,
        size.width * .52,
        size.height * .72,
        size.width - 40,
        58,
      );
    canvas.drawPath(path, route);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
