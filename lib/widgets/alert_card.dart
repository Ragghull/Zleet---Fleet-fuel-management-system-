import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../models/fleet_models.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';
import 'status_chip.dart';

class AlertCard extends StatelessWidget {
  const AlertCard({super.key, required this.alert});

  final FleetAlert alert;

  @override
  Widget build(BuildContext context) {
    final color = switch (alert.severity) {
      AlertSeverity.low => AppColors.green,
      AlertSeverity.medium => AppColors.amber,
      AlertSeverity.high => Colors.deepOrange,
      AlertSeverity.critical => AppColors.red,
    };

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Iconsax.warning_2, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        alert.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                    StatusChip.alert(alert.severity),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  alert.message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Text(
                  '${alert.vehicleNumber} • ${_time(alert.timestamp)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _time(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
