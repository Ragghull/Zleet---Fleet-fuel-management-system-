import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fleet_fuel_monitoring_system/main.dart';

void main() {
  testWidgets('Zleet app renders dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const FleetFuelApp());

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Zleet Command Center'), findsOneWidget);
    expect(find.text('Total Vehicles'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
