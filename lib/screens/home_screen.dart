import 'package:flutter/material.dart';
import 'package:water_me/widgets/schedule_section_card.dart';

import '../models/plant.dart';
import '../services/plant_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_card.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Plant> _plants = [];
  bool _loading = true;
  int _tabIndex = 0;

  /// Breakpoint at which we show header navigation instead of bottom nav.
  static const double _wideBreakpoint = 700;

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  Future<void> _loadPlants() async {
    final loaded = await PlantStorage.loadPlants();
    setState(() {
      _plants = loaded;
      _loading = false;
    });
  }

  Future<void> _persist() async {
    await PlantStorage.savePlants(_plants);
  }

  Future<void> _waterNow(Plant plant) async {
    final idx = _plants.indexWhere((p) => p.id == plant.id);
    if (idx == -1) return;
    setState(() {
      _plants[idx] = plant.copyWith(lastWatered: DateTime.now());
    });
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${plant.name} watered')));
  }

  Future<void> _openAdd() async {
    final result = await Navigator.push<Plant>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditScreen()),
    );
    if (result != null) {
      setState(() => _plants.add(result));
      await _persist();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${result.name} added')));
    }
  }

  Future<void> _openDetail(Plant plant) async {
    final result = await Navigator.push<PlantAction>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(plant: plant)),
    );
    if (result == null) return;

    if (result.deleted) {
      setState(() => _plants.removeWhere((p) => p.id == plant.id));
      await _persist();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${plant.name} deleted')));
    } else if (result.updated != null) {
      final idx = _plants.indexWhere((p) => p.id == result.updated!.id);
      if (idx != -1) {
        setState(() => _plants[idx] = result.updated!);
        await _persist();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${result.updated!.name} updated')),
        );
      }
    }
  }

  Future<void> _openSettings() async {
    final cleared = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    if (cleared == true) {
      setState(() => _plants.clear());
      await PlantStorage.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All plants deleted')));
    }
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: AppTheme.cardDecoration(radius: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_florist,
                size: 56,
                color: AppColors.green.withValues(alpha: .7),
              ),
              const SizedBox(height: 16),
              const Text(
                'No plants yet',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap + to add your first plant.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListTab() {
    if (_plants.isEmpty) return _emptyState();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _plants.length,
      itemBuilder: (_, i) {
        final p = _plants[i];
        return PlantCard(
          plant: p,
          onTap: () => _openDetail(p),
          onWater: () => _waterNow(p),
        );
      },
    );
  }

  Widget _buildScheduleTab() {
    if (_plants.isEmpty) return _emptyState();

    final overdue = _plants.where((p) => p.daysUntilNextWater < 0).toList();
    final today = _plants.where((p) => p.daysUntilNextWater == 0).toList();
    final thisWeek = _plants
        .where((p) => p.daysUntilNextWater > 0 && p.daysUntilNextWater <= 7)
        .toList();
    final later = _plants.where((p) => p.daysUntilNextWater > 7).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 10),
      children: [
        ScheduleSectionCard(
          title: 'Overdue',
          accent: AppColors.red,
          icon: Icons.error_outline,
          plants: overdue,
          initiallyExpanded: true,
          onWater: _waterNow,
          onTapPlant: _openDetail,
        ),
        ScheduleSectionCard(
          title: 'Due today',
          accent: AppColors.amber,
          icon: Icons.today,
          plants: today,
          initiallyExpanded: true,
          onWater: _waterNow,
          onTapPlant: _openDetail,
        ),
        ScheduleSectionCard(
          title: 'Next 7 days',
          accent: AppColors.green,
          icon: Icons.event,
          plants: thisWeek,
          initiallyExpanded: true,
          onWater: _waterNow,
          onTapPlant: _openDetail,
        ),
        ScheduleSectionCard(
          title: 'Later',
          accent: Colors.blueGrey,
          icon: Icons.schedule,
          plants: later,
          initiallyExpanded: false,
          onWater: _waterNow,
          onTapPlant: _openDetail,
        ),
      ],
    );
  }

  /// Header navigation for wide screens (web / desktop / tablet).
  Widget _wideNavigation() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _navButton(
          icon: Icons.local_florist,
          label: 'Plants',
          selected: _tabIndex == 0,
          onTap: () => setState(() => _tabIndex = 0),
        ),
        _navButton(
          icon: Icons.calendar_today,
          label: 'Schedule',
          selected: _tabIndex == 1,
          onTap: () => setState(() => _tabIndex = 1),
        ),
      ],
    );
  }

  Widget _navButton({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: selected
            ? Colors.white
            : Colors.white.withValues(alpha: 0.72),
        backgroundColor: selected
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isWide = MediaQuery.of(context).size.width >= _wideBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabIndex == 0 ? 'Water Me' : 'Schedule'),
        actions: [
          if (isWide) ...[_wideNavigation(), const SizedBox(width: 8)],
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
        actionsPadding: EdgeInsets.only(right: 14),
      ),
      body: _tabIndex == 0 ? _buildListTab() : _buildScheduleTab(),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add plant'),
            )
          : null,
      bottomNavigationBar: isWide
          ? null
          : ClipRRect(
              borderRadius: BorderRadiusGeometry.only(
                topLeft: .circular(16),
                topRight: .circular(16),
              ),
              child: BottomNavigationBar(
                unselectedItemColor: Colors.white,
                selectedItemColor: Colors.white,
                showUnselectedLabels: false,
                currentIndex: _tabIndex,
                onTap: (i) => setState(() => _tabIndex = i),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.local_florist),
                    label: 'Plants',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_today),
                    label: 'Schedule',
                  ),
                ],
              ),
            ),
    );
  }
}
