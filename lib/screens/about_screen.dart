// Owner: Adam — About screen with team info and Pinned Machines (E1 display).
import 'package:flutter/material.dart';

import '../models/laundry_machine.dart';
import '../widgets/machine_card.dart';

class AboutScreen extends StatelessWidget {
  final List<LaundryMachine> pinnedMachines;

  const AboutScreen({super.key, required this.pinnedMachines});

  static const List<Map<String, String>> _team = [
    {
      'name': 'Muhammad Dinie Haiqal Bin Hamzah',
      'matric': '2312409',
      'role': 'Model, dummy data, storage, Home screen, search, '
          'Free/Busy filter & free count',
    },
    {
      'name': 'Muhammad Faiz Nabil Bin Faizan',
      'matric': '2315641',
      'role': 'Add/Edit form, validation, delete confirmation, '
          'MachineCard & E1 Favourite',
    },
    {
      'name': 'Muhammad Danish Asyraaf Bin Mohd Parid',
      'matric': '2313409',
      'role': 'Detail screen, Free/Busy toggle, status updates & E8 Status badge',
    },
    {
      'name': 'Adam Muzzammil Bin Mohd Saiful Nizam',
      'matric': '2313233',
      'role': 'About screen, Pinned Machines, E2 Sorting, UI consistency & README',
    },
  ];

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // App header
          Card(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: colors.primary,
                    child: Icon(Icons.local_laundry_service,
                        size: 34, color: colors.onPrimary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Laundry Watch',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Text('Version 1.0.0'),
                  const SizedBox(height: 10),
                  const Text(
                    'Check which washers and dryers in your IIUM Mahallah are '
                    'free or busy. Machine information is stored locally on '
                    'this device — it is a prototype and is not connected to '
                    'real machines.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          _sectionTitle(context, 'Course Information'),
          const Card(
            margin: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.school_outlined),
                  title: Text('CSCI 4311 Mobile Application Development'),
                  subtitle: Text('Semester 1, 2026/2027 · Section 2'),
                ),
                ListTile(
                  leading: Icon(Icons.topic_outlined),
                  title: Text('Topic #15 – Laundry Watch'),
                  subtitle: Text('Extensions: E1 Favourite, E2 Sort, '
                      'E8 Status badge'),
                ),
              ],
            ),
          ),

          _sectionTitle(context, 'Team Members & Responsibilities'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: _team.map((member) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: const Icon(Icons.person),
                  ),
                  title: Text('${member['name']} (${member['matric']})'),
                  subtitle: Text(member['role']!),
                  isThreeLine: true,
                );
              }).toList(),
            ),
          ),

          _sectionTitle(context, 'Pinned Machines (${pinnedMachines.length})'),
          if (pinnedMachines.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('No pinned machines yet. Tap the star on a machine '
                  'to pin it.'),
            ),
          // Same reusable MachineCard as the Home screen.
          ...pinnedMachines.map((m) => MachineCard(machine: m)),
        ],
      ),
    );
  }
}
