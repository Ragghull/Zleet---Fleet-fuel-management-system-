import 'package:flutter/material.dart';

import '../models/fleet_models.dart';
import '../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip.vehicle(this.status, {super.key}) : severity = null;
  const StatusChip.alert(this.severity, {super.key}) : status = null;

  final VehicleStatus? status;
  final AlertSeverity? severity;

  @override
  Widget build(BuildContext context) {
    final label = status != null
        ? _statusLabel(status!)
        : _severityLabel(severity!);
    final color = status != null
        ? _statusColor(status!)
        : _severityColor(severity!);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .88, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: .20),
              color.withValues(alpha: .08),
            ],
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: .30)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: .46),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(VehicleStatus status) => switch (status) {
    VehicleStatus.running => 'Running',
    VehicleStatus.stopped => 'Stopped',
    VehicleStatus.idle => 'Idle',
  };

  Color _statusColor(VehicleStatus status) => switch (status) {
    VehicleStatus.running => AppColors.green,
    VehicleStatus.stopped => AppColors.red,
    VehicleStatus.idle => AppColors.amber,
  };

  String _severityLabel(AlertSeverity severity) => switch (severity) {
    AlertSeverity.low => 'Low',
    AlertSeverity.medium => 'Medium',
    AlertSeverity.high => 'High',
    AlertSeverity.critical => 'Critical',
  };

  Color _severityColor(AlertSeverity severity) => switch (severity) {
    AlertSeverity.low => AppColors.green,
    AlertSeverity.medium => AppColors.amber,
    AlertSeverity.high => Colors.deepOrange,
    AlertSeverity.critical => AppColors.red,
  };
}
