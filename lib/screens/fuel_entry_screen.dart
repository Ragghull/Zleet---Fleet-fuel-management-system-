import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../models/fleet_models.dart';
import '../providers/fleet_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';
import '../widgets/section_header.dart';

class FuelEntryScreen extends StatefulWidget {
  const FuelEntryScreen({super.key});

  @override
  State<FuelEntryScreen> createState() => _FuelEntryScreenState();
}

class _FuelEntryScreenState extends State<FuelEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  String? _vehicleId;
  DateTime _date = DateTime(2026, 5, 7);

  @override
  void dispose() {
    _amount.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  // ── Validators ─────────────────────────────────────────────────────────────

  String? _validateVehicle(String? v) {
    if (v == null || v.isEmpty) return 'Please select a vehicle';
    return null;
  }

  String? _validateAmount(String? v) {
    if (v == null || v.trim().isEmpty) return 'Fuel amount is required';
    final n = double.tryParse(v);
    if (n == null) return 'Must be a valid number';
    if (n <= 0) return 'Amount must be greater than 0';
    return null;
  }

  String? _validateCost(String? v) {
    if (v == null || v.trim().isEmpty) return 'Cost is required';
    final n = double.tryParse(v);
    if (n == null) return 'Must be a valid number';
    if (n < 0) return 'Cost cannot be negative';
    return null;
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<FleetProvider>();
    final vehicles = provider.vehicles;
    final effectiveVehicleId =
        _vehicleId ?? (vehicles.isNotEmpty ? vehicles.first.id : '');

    provider.addFuelEntry(
      FuelEntry(
        vehicleId: effectiveVehicleId,
        amount: double.parse(_amount.text),
        cost: double.parse(_cost.text),
        date: _date,
        notes: _notes.text,
      ),
    );
    _amount.clear();
    _cost.clear();
    _notes.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text(
              'Fuel entry saved locally for this session.',
              style: TextStyle(fontWeight: FontWeight.w800),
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
    final provider = context.watch<FleetProvider>();
    final vehicles = provider.vehicles;

    // Ensure _vehicleId is valid (in case vehicles list changed)
    if (_vehicleId == null && vehicles.isNotEmpty) {
      _vehicleId = vehicles.first.id;
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.isMobile(context) ? 18 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Fuel Entry',
              subtitle:
                  'Add a local-only fuel transaction with a clean operational form.',
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 900;
                final form = _FormCard(
                  formKey: _formKey,
                  amount: _amount,
                  cost: _cost,
                  notes: _notes,
                  vehicleId: _vehicleId,
                  vehicles: vehicles,
                  date: _date,
                  onVehicleChanged: (value) =>
                      setState(() => _vehicleId = value ?? _vehicleId),
                  onDateChanged: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2027),
                      initialDate: _date,
                    );
                    if (picked != null) {
                      setState(() => _date = picked);
                    }
                  },
                  onSubmit: _submit,
                  validateVehicle: _validateVehicle,
                  validateAmount: _validateAmount,
                  validateCost: _validateCost,
                );
                final summary = const _LocalEntries();
                if (stacked) {
                  return Column(
                    children: [form, const SizedBox(height: 18), summary],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: form),
                    const SizedBox(width: 18),
                    Expanded(child: summary),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Form Card ─────────────────────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.formKey,
    required this.amount,
    required this.cost,
    required this.notes,
    required this.vehicleId,
    required this.vehicles,
    required this.date,
    required this.onVehicleChanged,
    required this.onDateChanged,
    required this.onSubmit,
    required this.validateVehicle,
    required this.validateAmount,
    required this.validateCost,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController amount;
  final TextEditingController cost;
  final TextEditingController notes;
  final String? vehicleId;
  final List<Vehicle> vehicles;
  final DateTime date;
  final ValueChanged<String?> onVehicleChanged;
  final VoidCallback onDateChanged;
  final VoidCallback onSubmit;
  final FormFieldValidator<String> validateVehicle;
  final FormFieldValidator<String> validateAmount;
  final FormFieldValidator<String> validateCost;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Fuel Transaction',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 22),

            // Vehicle dropdown — uses live provider vehicles
            DropdownButtonFormField<String>(
              value: vehicleId,
              decoration: const InputDecoration(
                labelText: 'Vehicle *',
                prefixIcon: Icon(Iconsax.truck_fast),
              ),
              items: [
                for (final vehicle in vehicles)
                  DropdownMenuItem(
                    value: vehicle.id,
                    child: Text(vehicle.number),
                  ),
              ],
              onChanged: onVehicleChanged,
              validator: validateVehicle,
            ),
            const SizedBox(height: 16),

            // Fuel amount
            TextFormField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Fuel amount (litres) *',
                prefixIcon: Icon(Iconsax.gas_station),
              ),
              validator: validateAmount,
            ),
            const SizedBox(height: 16),

            // Cost
            TextFormField(
              controller: cost,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Cost (₹) *',
                prefixIcon: Icon(Iconsax.money),
              ),
              validator: validateCost,
            ),
            const SizedBox(height: 16),

            // Date picker
            InkWell(
              onTap: onDateChanged,
              borderRadius: BorderRadius.circular(18),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date *',
                  prefixIcon: Icon(Iconsax.calendar_1),
                ),
                child: Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: notes,
              minLines: 4,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),

            // Submit
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onSubmit,
                icon: const Icon(Iconsax.tick_circle),
                label: const Text('Submit Entry'),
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
    );
  }
}

// ── Session Entries Panel ─────────────────────────────────────────────────────

class _LocalEntries extends StatelessWidget {
  const _LocalEntries();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FleetProvider>();
    final entries = provider.entries;

    // Build a lookup map: vehicleId → vehicleNumber
    final vehicleMap = {
      for (final v in provider.vehicles) v.id: v.number,
    };

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session Entries',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Submitted entries appear here until the app restarts.',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.blue,
                ),
              ),
            )
          else
            for (final entry in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${entry.amount.toStringAsFixed(0)} L  •  ₹${entry.cost.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: Text(
                  vehicleMap[entry.vehicleId] ??
                      (entry.notes.isEmpty ? entry.vehicleId : entry.notes),
                ),
                trailing: Text(
                  '${entry.date.day}/${entry.date.month}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
