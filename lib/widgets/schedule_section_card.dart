import 'package:flutter/material.dart';
import 'package:water_me/models/plant.dart';
import 'package:water_me/theme/app_theme.dart';
import 'package:water_me/widgets/schedule_row.dart';

class ScheduleSectionCard extends StatelessWidget {
  final String title;
  final Color accent;
  final IconData icon;
  final List<Plant> plants;
  final bool initiallyExpanded;
  final void Function(Plant) onWater;
  final void Function(Plant) onTapPlant;

  const ScheduleSectionCard({
    super.key,
    required this.title,
    required this.accent,
    required this.icon,
    required this.plants,
    required this.initiallyExpanded,
    required this.onWater,
    required this.onTapPlant,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: AppTheme.cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.only(bottom: 6),
          iconColor: accent,
          collapsedIconColor: accent,
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: accent.withValues(alpha: .30)),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${plants.length}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          children: plants.isEmpty
              ? [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Nothing here.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ]
              : plants.map((p) {
                  return ScheduleRow(
                    plant: p,
                    accent: accent,
                    onWater: () => onWater(p),
                    onTap: () => onTapPlant(p),
                  );
                }).toList(),
        ),
      ),
    );
  }
}
