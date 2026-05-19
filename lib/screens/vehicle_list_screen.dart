import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../models/fleet_models.dart';
import '../providers/fleet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';
import '../widgets/search_filter_bar.dart';
import '../widgets/section_header.dart';
import '../widgets/vehicle_card.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    final columns = Responsive.gridColumns(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 18 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: SectionHeader(
                    title: 'Vehicle Fleet',
                    subtitle:
                        'Scan live status, driver assignment, fuel level, speed, and location.',
                  ),
                ),
                const SizedBox(width: 12),
                _AddVehicleButton(),
              ],
            ),
            const SizedBox(height: 22),
            const SearchFilterBar(),
            const SizedBox(height: 22),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.vehicles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
                childAspectRatio: Responsive.isMobile(context) ? 1.12 : 1.25,
              ),
              itemBuilder: (context, index) {
                final vehicle = provider.vehicles[index];
                return VehicleCard(
                  vehicle: vehicle,
                  onTap: () => provider.selectVehicle(vehicle),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Add Vehicle Button ────────────────────────────────────────────────────────

class _AddVehicleButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showAddVehicleModal(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.electricBlue.withValues(alpha: .24),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.add, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Add Vehicle',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddVehicleModal(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .55),
      builder: (_) => const _AddVehicleDialog(),
    );
  }
}

// ── Add Vehicle Dialog ────────────────────────────────────────────────────────

class _AddVehicleDialog extends StatefulWidget {
  const _AddVehicleDialog();

  @override
  State<_AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends State<_AddVehicleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _numberCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _driverCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _currentFuelCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  VehicleStatus _status = VehicleStatus.stopped;

  @override
  void dispose() {
    _numberCtrl.dispose();
    _typeCtrl.dispose();
    _driverCtrl.dispose();
    _phoneCtrl.dispose();
    _capacityCtrl.dispose();
    _currentFuelCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  // ── Validators ──────────────────────────────────────────────────────────────

  String? _required(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required';
    final digits = v.replaceAll(RegExp(r'[\s\-\+\(\)]'), '');
    if (!RegExp(r'^\d{7,15}$').hasMatch(digits)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? _validateCapacity(String? v) {
    if (v == null || v.trim().isEmpty) return 'Fuel capacity is required';
    final n = double.tryParse(v);
    if (n == null) return 'Must be a number';
    if (n <= 0) return 'Must be greater than 0';
    return null;
  }

  String? _validateCurrentFuel(String? v) {
    if (v == null || v.trim().isEmpty) return 'Current fuel is required';
    final n = double.tryParse(v);
    if (n == null) return 'Must be a number';
    if (n < 0) return 'Cannot be negative';
    final capacity = double.tryParse(_capacityCtrl.text) ?? 0;
    if (capacity > 0 && n > capacity) {
      return 'Cannot exceed fuel capacity ($capacity L)';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final capacity = double.parse(_capacityCtrl.text);
    final currentFuel = double.parse(_currentFuelCtrl.text);
    final fuelPercent = capacity > 0 ? (currentFuel / capacity) * 100 : 0.0;

    final vehicle = Vehicle(
      id: 'v_${DateTime.now().millisecondsSinceEpoch}',
      number: _numberCtrl.text.trim().toUpperCase(),
      vehicleType: _typeCtrl.text.trim(),
      driver: Driver(
        name: _driverCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        rating: 4.5,
        license: 'N/A',
      ),
      fuelCapacity: capacity,
      fuelLevel: fuelPercent,
      speed: 0,
      status: _status,
      location: _locationCtrl.text.trim().isEmpty
          ? 'Unknown'
          : _locationCtrl.text.trim(),
      lastService: 'Not recorded',
      efficiency: 0,
    );

    context.read<FleetProvider>().addVehicle(vehicle);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              '${vehicle.number} added to fleet',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        backgroundColor: AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 40,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: GlassCard(
          radius: 28,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Iconsax.truck_fast,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Add New Vehicle',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Iconsax.close_circle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Vehicle Number
                  TextFormField(
                    controller: _numberCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Vehicle Number *',
                      prefixIcon: Icon(Iconsax.truck),
                      hintText: 'e.g. TN 09 BF 4821',
                    ),
                    validator: (v) => _required(v, 'Vehicle number'),
                  ),
                  const SizedBox(height: 14),

                  // Vehicle Type
                  TextFormField(
                    controller: _typeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Vehicle Type *',
                      prefixIcon: Icon(Iconsax.category),
                      hintText: 'e.g. Tata Ace EV',
                    ),
                    validator: (v) => _required(v, 'Vehicle type'),
                  ),
                  const SizedBox(height: 14),

                  // Driver Name
                  TextFormField(
                    controller: _driverCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Driver Name *',
                      prefixIcon: Icon(Iconsax.profile_circle),
                    ),
                    validator: (v) => _required(v, 'Driver name'),
                  ),
                  const SizedBox(height: 14),

                  // Phone
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Driver Phone *',
                      prefixIcon: Icon(Iconsax.call),
                    ),
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 14),

                  // Fuel Capacity & Current Fuel (side by side on wider screens)
                  isMobile
                      ? Column(
                          children: [
                            TextFormField(
                              controller: _capacityCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Fuel Capacity (L) *',
                                prefixIcon: Icon(Iconsax.gas_station),
                              ),
                              validator: _validateCapacity,
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _currentFuelCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Current Fuel (L) *',
                                prefixIcon: Icon(Iconsax.gas_station),
                              ),
                              validator: _validateCurrentFuel,
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _capacityCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Fuel Capacity (L) *',
                                  prefixIcon: Icon(Iconsax.gas_station),
                                ),
                                validator: _validateCapacity,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: TextFormField(
                                controller: _currentFuelCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Current Fuel (L) *',
                                  prefixIcon: Icon(Iconsax.gas_station),
                                ),
                                validator: _validateCurrentFuel,
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 14),

                  // Location
                  TextFormField(
                    controller: _locationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      prefixIcon: Icon(Iconsax.location),
                      hintText: 'e.g. OMR, Chennai',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Status
                  DropdownButtonFormField<VehicleStatus>(
                    value: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status *',
                      prefixIcon: Icon(Iconsax.status),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: VehicleStatus.running,
                        child: Text('Running'),
                      ),
                      DropdownMenuItem(
                        value: VehicleStatus.stopped,
                        child: Text('Stopped'),
                      ),
                      DropdownMenuItem(
                        value: VehicleStatus.idle,
                        child: Text('Idle'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _status = v!),
                    validator: (v) => v == null ? 'Status is required' : null,
                  ),
                  const SizedBox(height: 24),

                  // Submit
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Iconsax.tick_circle),
                      label: const Text('Add Vehicle'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
