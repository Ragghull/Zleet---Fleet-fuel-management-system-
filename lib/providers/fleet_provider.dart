import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../models/fleet_models.dart';

class FleetProvider extends ChangeNotifier {
  int _selectedIndex = 0;
  ThemeMode _themeMode = ThemeMode.light;
  bool _maintenanceAlerts = true;
  bool _fuelAlerts = true;
  String _query = '';
  Vehicle? _selectedVehicle;
  final List<FuelEntry> _entries = [];

  // Mutable vehicle list — starts with dummy data, new vehicles are appended.
  final List<Vehicle> _vehicles = List.of(DummyData.vehicles);

  int get selectedIndex => _selectedIndex;
  ThemeMode get themeMode => _themeMode;
  bool get maintenanceAlerts => _maintenanceAlerts;
  bool get fuelAlerts => _fuelAlerts;
  String get query => _query;
  Vehicle get selectedVehicle => _selectedVehicle ?? _vehicles.first;
  List<FuelEntry> get entries => List.unmodifiable(_entries);

  List<Vehicle> get vehicles {
    if (_query.trim().isEmpty) return List.unmodifiable(_vehicles);
    final q = _query.toLowerCase();
    return _vehicles.where((vehicle) {
      return vehicle.number.toLowerCase().contains(q) ||
          vehicle.driver.name.toLowerCase().contains(q) ||
          vehicle.location.toLowerCase().contains(q);
    }).toList();
  }

  // ── Dynamic stats ──────────────────────────────────────────────────────────

  int get totalVehicles => _vehicles.length;

  int get runningVehicles =>
      _vehicles.where((v) => v.status == VehicleStatus.running).length;

  int get stoppedVehicles =>
      _vehicles.where((v) => v.status == VehicleStatus.stopped).length;

  /// Total fuel consumed across all session entries + dummy baseline.
  double get totalFuelConsumed {
    final sessionTotal = _entries.fold<double>(0, (sum, e) => sum + e.amount);
    return 1074 + sessionTotal; // 1074 L is the dummy baseline
  }

  int get alertCount => DummyData.alerts.length;

  /// Weekly fuel values updated with session entries.
  List<double> get weeklyFuelValues {
    final base = List<double>.from(DummyData.weeklyFuel);
    for (final entry in _entries) {
      base[base.length - 1] = base[base.length - 1] + entry.amount;
    }
    return base;
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  void selectTab(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    _selectedIndex = 2;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  // ── Theme / Preferences ────────────────────────────────────────────────────

  void toggleTheme(bool dark) {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void toggleMaintenanceAlerts(bool value) {
    _maintenanceAlerts = value;
    notifyListeners();
  }

  void toggleFuelAlerts(bool value) {
    _fuelAlerts = value;
    notifyListeners();
  }

  // ── Fuel Entries ───────────────────────────────────────────────────────────

  void addFuelEntry(FuelEntry entry) {
    _entries.insert(0, entry);
    notifyListeners();
  }

  // ── Vehicle Management ─────────────────────────────────────────────────────

  void addVehicle(Vehicle vehicle) {
    _vehicles.add(vehicle);
    notifyListeners();
  }
}
