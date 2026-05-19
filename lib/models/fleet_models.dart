import 'package:flutter/material.dart';

enum VehicleStatus { running, stopped, idle }

enum AlertSeverity { low, medium, high, critical }

class Vehicle {
  const Vehicle({
    required this.id,
    required this.number,
    required this.driver,
    required this.fuelLevel,
    required this.speed,
    required this.status,
    required this.location,
    required this.lastService,
    required this.vehicleType,
    required this.efficiency,
    this.fuelCapacity = 100,
  });

  final String id;
  final String number;
  final Driver driver;
  final double fuelLevel;
  final int speed;
  final VehicleStatus status;
  final String location;
  final String lastService;
  final String vehicleType;
  final double efficiency;
  final double fuelCapacity;
}

class Driver {
  const Driver({
    required this.name,
    required this.phone,
    required this.rating,
    required this.license,
  });

  final String name;
  final String phone;
  final double rating;
  final String license;
}

class FuelLog {
  const FuelLog({
    required this.vehicleId,
    required this.vehicleNumber,
    required this.amount,
    required this.cost,
    required this.date,
    required this.station,
    required this.notes,
  });

  final String vehicleId;
  final String vehicleNumber;
  final double amount;
  final double cost;
  final DateTime date;
  final String station;
  final String notes;
}

class FleetAlert {
  const FleetAlert({
    required this.vehicleNumber,
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
  });

  final String vehicleNumber;
  final String title;
  final String message;
  final AlertSeverity severity;
  final DateTime timestamp;
}

class FuelEntry {
  const FuelEntry({
    required this.vehicleId,
    required this.amount,
    required this.cost,
    required this.date,
    required this.notes,
  });

  final String vehicleId;
  final double amount;
  final double cost;
  final DateTime date;
  final String notes;
}

class NavItem {
  const NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}
