import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../utils/responsive.dart';
import '../widgets/alert_card.dart';
import '../widgets/section_header.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 18 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Fuel Alerts',
              subtitle:
                  'Abnormal fuel usage, idle burn, service risk, and route anomalies.',
            ),
            const SizedBox(height: 22),
            for (final alert in DummyData.alerts) ...[
              AlertCard(alert: alert),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}
