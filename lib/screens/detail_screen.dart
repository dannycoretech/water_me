import 'package:flutter/material.dart';

import '../../models/plant.dart';
import 'add_edit_screen.dart';

/// What the detail screen returns to the home screen.
class PlantAction {
  final Plant? updated;
  final bool deleted;
  const PlantAction.updated(Plant this.updated) : deleted = false;
  const PlantAction.deleted() : updated = null, deleted = true;
}

class DetailScreen extends StatefulWidget {
  final Plant plant;
  const DetailScreen({super.key, required this.plant});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Plant _plant;

  @override
  void initState() {
    super.initState();
    _plant = widget.plant;
  }

  void _waterNow() {
    setState(() {
      _plant = _plant.copyWith(lastWatered: DateTime.now());
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${_plant.name} watered')));
  }

  Future<void> _edit() async {
    final edited = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(builder: (_) => AddEditScreen(existing: _plant)),
    );
    if (edited != null) setState(() => _plant = edited);
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete plant?'),
        content: Text('Remove ${_plant.name} permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.pop(context, const PlantAction.deleted());
    }
  }

  void _done() {
    Navigator.pop(context, PlantAction.updated(_plant));
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _dueLabel() {
    final d = _plant.daysUntilNextWater;
    if (d < 0) return '${-d} day(s) overdue';
    if (d == 0) return 'today';
    return 'in $d day(s)';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_plant.name),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _done,
          ),
          actions: [
            IconButton(icon: const Icon(Icons.edit), onPressed: _edit),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _confirmDelete,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row(
                      'Species',
                      _plant.species.isEmpty ? '—' : _plant.species,
                    ),
                    const SizedBox(height: 8),
                    _row('Water every', '${_plant.intervalDays} day(s)'),
                    const SizedBox(height: 8),
                    _row('Last watered', _fmt(_plant.lastWatered)),
                    const SizedBox(height: 8),
                    _row('Next watering', _dueLabel()),
                    if (_plant.note.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _row('Note', _plant.note),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _waterNow,
              icon: const Icon(Icons.water_drop),
              label: const Text('Water now'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }
}
