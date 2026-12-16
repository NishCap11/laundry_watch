// Owner: Dinie — Home screen: list, free count, search and filters.
// Sort menu (E2) by Adam.
import 'package:flutter/material.dart';

import '../models/laundry_machine.dart';
import '../services/laundry_storage.dart';
import '../widgets/machine_card.dart';
import 'about_screen.dart';
import 'detail_screen.dart';
import 'machine_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<LaundryMachine> _machines = [];
  bool _isLoading = true;

  String _searchText = '';
  String _selectedFilter = 'All'; 
  String _sortBy = 'name'; 

  static const List<String> _filters = ['All', 'Free', 'Busy', 'Favourite'];

  @override
  void initState() {
    super.initState();
    _loadMachines();
  }

  // ---------- Storage ----------

  Future<void> _loadMachines() async {
    final machines = await LaundryStorage.loadMachines();
    if (!mounted) return;
    setState(() {
      _machines = machines;
      _isLoading = false;
    });
  }

  Future<void> _save() async {
    await LaundryStorage.saveMachines(_machines);
  }

  // ---------- CRUD ----------

  Future<void> _addMachine() async {
    final newMachine = await Navigator.push<LaundryMachine>(
      context,
      MaterialPageRoute(builder: (_) => const MachineFormScreen()),
    );
    if (newMachine == null) return; 
    setState(() => _machines.add(newMachine));
    await _save();
  }

 
  Future<void> _updateMachine(LaundryMachine updated) async {
    setState(() {
      final index = _machines.indexWhere((m) => m.id == updated.id);
      if (index != -1) _machines[index] = updated;
    });
    await _save();
  }

  Future<void> _deleteMachine(LaundryMachine machine) async {
    setState(() => _machines.removeWhere((m) => m.id == machine.id));
    await _save();
  }

  void _toggleFavourite(LaundryMachine machine) {
    _updateMachine(machine.copyWith(isFavourite: !machine.isFavourite));
  }

  // ---------- Navigation ----------

  void _openDetail(LaundryMachine machine) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          machine: machine,
          onUpdate: _updateMachine,
          onDelete: _deleteMachine,
        ),
      ),
    );
  }

  void _openAbout() {
    final pinned = _machines.where((m) => m.isFavourite).toList();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AboutScreen(pinnedMachines: pinned)),
    );
  }

  // ---------- Search + Filter + Sort ----------

  List<LaundryMachine> get _visibleMachines {
    final query = _searchText.trim().toLowerCase();

    final result = _machines.where((m) {
      // 1. Search: name, mahallah or type contains the text.
      final matchesSearch = query.isEmpty ||
          m.name.toLowerCase().contains(query) ||
          m.mahallah.toLowerCase().contains(query) ||
          m.type.toLowerCase().contains(query);

      // 2. Filter chip.
      bool matchesFilter;
      switch (_selectedFilter) {
        case 'Free':
          matchesFilter = m.isFree;
        case 'Busy':
          matchesFilter = !m.isFree;
        case 'Favourite':
          matchesFilter = m.isFavourite;
        default:
          matchesFilter = true; // All
      }

      return matchesSearch && matchesFilter;
    }).toList();

    // 3. Sort (E2).
    if (_sortBy == 'name') {
      result.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
    }
    return result;
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    
    final int freeCount = _machines.where((m) => m.isFree).length;
    final visible = _visibleMachines;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laundry Watch'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'name', child: Text('Sort by Name (A–Z)')),
              PopupMenuItem(value: 'newest', child: Text('Sort by Newest')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: _openAbout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Free machine count (Topic #15 requirement)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.local_laundry_service,
                          color: colors.onPrimary, size: 36),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$freeCount of ${_machines.length} Machines Free',
                              key: const Key('freeCount'),
                              style: TextStyle(
                                color: colors.onPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Tap a machine to update its status',
                              style: TextStyle(
                                color: colors.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Search field
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: TextField(
                    key: const Key('searchField'),
                    onChanged: (text) => setState(() => _searchText = text),
                    decoration: const InputDecoration(
                      hintText: 'Search name, mahallah or type...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),

                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: _filters.map((label) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _selectedFilter == label,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = label),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Machine list
                Expanded(
                  child: visible.isEmpty
                      ? const Center(child: Text('No machines found'))
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 88),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final machine = visible[index];
                            return MachineCard(
                              key: ValueKey(machine.id),
                              machine: machine,
                              onTap: () => _openDetail(machine),
                              onFavouriteToggle: () =>
                                  _toggleFavourite(machine),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMachine,
        icon: const Icon(Icons.add),
        label: const Text('Add Machine'),
      ),
    );
  }
}
