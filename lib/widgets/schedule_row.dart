import 'package:flutter/material.dart';
import 'package:water_me/models/plant.dart';
import 'package:water_me/theme/app_theme.dart';

class ScheduleRow extends StatelessWidget {
  final Plant plant;
  final Color accent;
  final VoidCallback onWater;
  final VoidCallback onTap;

  const ScheduleRow({
    super.key,
    required this.plant,
    required this.accent,
    required this.onWater,
    required this.onTap,
  });

  String _dueLabel(Plant p) {
    final d = p.daysUntilNextWater;
    if (d < 0) return 'Overdue by ${-d} day${-d == 1 ? '' : 's'}';
    if (d == 0) return 'Due today';
    return 'In $d day${d == 1 ? '' : 's'}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _dueLabel(plant),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              iconSize: 22,
              tooltip: 'Water now',
              onPressed: onWater,
              icon: Icon(Icons.water_drop_outlined, color: accent),
            ),
          ],
        ),
      ),
    );
  }
}
