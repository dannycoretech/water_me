import 'package:flutter/material.dart';

import '../models/plant.dart';

class PlantCard extends StatelessWidget {
  final Plant plant;
  final VoidCallback onTap;
  final VoidCallback onWater;

  const PlantCard({
    super.key,
    required this.plant,
    required this.onTap,
    required this.onWater,
  });

  Color _colorFor(Urgency u) {
    switch (u) {
      case Urgency.overdue:
        return Colors.red.shade400;
      case Urgency.today:
        return Colors.amber.shade600;
      case Urgency.fine:
        return Colors.green.shade500;
    }
  }

  String _labelFor(Plant p) {
    final d = p.daysUntilNextWater;
    if (d < 0) return 'Overdue by ${-d} day${-d == 1 ? '' : 's'}';
    if (d == 0) return 'Due today';
    return 'In $d day${d == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(plant.urgency);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(Icons.local_florist, color: Colors.white, size: 20),
        ),
        title: Text(
          plant.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${plant.species.isEmpty ? '—' : plant.species}  •  ${_labelFor(plant)}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.water_drop_outlined),
          tooltip: 'Water now',
          onPressed: onWater,
        ),
      ),
    );
  }
}
