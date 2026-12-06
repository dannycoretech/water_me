import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../theme/app_theme.dart';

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
        return AppColors.red;
      case Urgency.today:
        return AppColors.amber;
      case Urgency.fine:
        return AppColors.green;
    }
  }

  String _labelFor(Plant p) {
    final d = p.daysUntilNextWater;
    if (d < 0) return 'Overdue by ${-d}d';
    if (d == 0) return 'Due today';
    return 'In $d day${d == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(plant.urgency);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: AppTheme.cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Row(
              children: [
                _Badge(color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        plant.species.isEmpty ? '—' : plant.species,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _DuePill(color: color, label: _labelFor(plant)),
                    ],
                  ),
                ),
                IconButton(
                  iconSize: 26,
                  tooltip: 'Water now',
                  onPressed: onWater,
                  icon: Icon(Icons.water_drop_outlined, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final Color color;
  const _Badge({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Icon(Icons.local_florist, color: color, size: 26),
    );
  }
}

class _DuePill extends StatelessWidget {
  final Color color;
  final String label;
  const _DuePill({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color.withValues(alpha: 0.95),
        ),
      ),
    );
  }
}
