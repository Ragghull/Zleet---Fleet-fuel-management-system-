import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../models/fleet_models.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'status_chip.dart';

class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle, this.onTap});

  final Vehicle vehicle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.blue.withValues(alpha: .10),
          Colors.white.withValues(alpha: .82),
          _statusColor(vehicle.status).withValues(alpha: .08),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.electricBlue.withValues(alpha: .22),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Iconsax.truck_fast, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.number,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.driver.name,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              StatusChip.vehicle(vehicle.status),
            ],
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: vehicle.fuelLevel / 100),
              duration: const Duration(milliseconds: 850),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  color: vehicle.fuelLevel < 30
                      ? AppColors.red
                      : AppColors.electricBlue,
                  backgroundColor: AppColors.border.withValues(alpha: .72),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${vehicle.fuelLevel.toStringAsFixed(0)}% fuel level',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Metric(
                icon: Iconsax.speedometer,
                label: '${vehicle.speed} km/h',
              ),
              _Metric(icon: Iconsax.location, label: vehicle.location),
              _Metric(
                icon: Iconsax.flash_1,
                label: '${vehicle.efficiency} km/l',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(VehicleStatus status) => switch (status) {
    VehicleStatus.running => AppColors.green,
    VehicleStatus.stopped => AppColors.red,
    VehicleStatus.idle => AppColors.amber,
  };
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
