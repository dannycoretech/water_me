import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../services/plant_storage.dart';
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

  List<Widget> _buildListTab() {
    if (_plants.isEmpty) {
      return [
        const Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No plants yet.\nTap + to add your first plant.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ];
    }
    return [
      Expanded(
        child: ListView.builder(
          itemCount: _plants.length,
          itemBuilder: (_, i) {
            final p = _plants[i];
            return PlantCard(
              plant: p,
              onTap: () => _openDetail(p),
              onWater: () => _waterNow(p),
            );
          },
        ),
      ),
    ];
  }

  Widget _buildScheduleTab() {
    final overdue = _plants.where((p) => p.daysUntilNextWater < 0).toList();
    final today = _plants.where((p) => p.daysUntilNextWater == 0).toList();
    final thisWeek = _plants
        .where((p) => p.daysUntilNextWater > 0 && p.daysUntilNextWater <= 7)
        .toList();
    final later = _plants.where((p) => p.daysUntilNextWater > 7).toList();

    if (_plants.isEmpty) {
      return const Center(child: Text('Nothing scheduled yet.'));
    }

    return ListView(
      children: [
        _scheduleSection('Overdue', overdue, Colors.red),
        _scheduleSection('Due today', today, Colors.amber),
        _scheduleSection('Next 7 days', thisWeek, Colors.green),
        _scheduleSection('Later', later, Colors.blueGrey),
      ],
    );
  }

  Widget _scheduleSection(String title, List<Plant> items, Color color) {
    return ExpansionTile(
      initiallyExpanded: title == 'Overdue' || title == 'Due today',
      title: Text('$title (${items.length})'),
      leading: Icon(Icons.circle, color: color, size: 14),
      children: items.isEmpty
          ? [const ListTile(title: Text('None'))]
          : items.map((p) {
              return ListTile(
                title: Text(p.name),
                subtitle: Text('Due: ${_dueLabel(p)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.water_drop_outlined),
                  onPressed: () => _waterNow(p),
                ),
                onTap: () => _openDetail(p),
              );
            }).toList(),
    );
  }

  String _dueLabel(Plant p) {
    final d = p.daysUntilNextWater;
    if (d < 0) return '${-d} day(s) overdue';
    if (d == 0) return 'today';
    return 'in $d day(s)';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabIndex == 0 ? 'Water Me' : 'Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: _tabIndex == 0
          ? Column(children: _buildListTab())
          : _buildScheduleTab(),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton(
              onPressed: _openAdd,
              tooltip: 'Add plant',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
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
    );
  }
}
