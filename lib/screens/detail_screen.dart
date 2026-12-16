// Owner: Danish — Machine Detail screen with Free/Busy toggle.
import 'package:flutter/material.dart';

import '../models/laundry_machine.dart';
import '../widgets/status_badge.dart';
import 'machine_form_screen.dart';

/// Shows one machine. Every change (status, favourite, edit) is sent back
/// to the Home screen through [onUpdate] so it is saved straight away.
class DetailScreen extends StatefulWidget {
  final LaundryMachine machine;
  final ValueChanged<LaundryMachine> onUpdate;
  final ValueChanged<LaundryMachine> onDelete;

  const DetailScreen({
    super.key,
    required this.machine,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  
  late LaundryMachine _machine;

  @override
  void initState() {
    super.initState();
    _machine = widget.machine;
  }

  void _applyChange(LaundryMachine updated) {
    setState(() => _machine = updated);
    widget.onUpdate(updated);
  }

  void _toggleStatus() {
    if (_machine.isFree) {
    
      _applyChange(_machine.copyWith(isFree: false, minutesLeft: 30));
    } else {
     
      _applyChange(_machine.copyWith(isFree: true, minutesLeft: 0));
    }
  }

  void _toggleFavourite() {
    _applyChange(_machine.copyWith(isFavourite: !_machine.isFavourite));
  }

  Future<void> _edit() async {
    final edited = await Navigator.push<LaundryMachine>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineFormScreen(machine: _machine),
      ),
    );
    if (edited == null) return; // user pressed back without saving
    _applyChange(edited);
  }

  Future<void> _confirmDelete() async {
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete machine?'),
        content: Text('"${_machine.name}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true) return; // cancelled
    widget.onDelete(_machine);
    if (mounted) Navigator.pop(context); // back to Home
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Text(label),
          const SizedBox(width: 12),
          // Expanded lets long values (e.g. Mahallah) wrap instead of overflow.
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = _machine;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Machine Details'),
        actions: [
          IconButton(
            tooltip: m.isFavourite ? 'Remove from favourites' : 'Add to favourites',
            icon: Icon(
              m.isFavourite ? Icons.star : Icons.star_border,
              color: m.isFavourite ? Colors.amber : null,
            ),
            onPressed: _toggleFavourite,
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: _edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      m.type == 'Washer'
                          ? Icons.local_laundry_service
                          : Icons.dry_cleaning,
                      size: 38,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    m.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(m.mahallah, style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  StatusBadge(machine: m, large: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Detail rows
          Card(
            child: Column(
              children: [
                _infoRow(Icons.apartment, 'Mahallah & Block', m.mahallah),
                _infoRow(Icons.category_outlined, 'Type', m.type),
                _infoRow(Icons.info_outline, 'Availability',
                    m.isFree ? 'Free' : 'Busy'),
                _infoRow(Icons.timer_outlined, 'Minutes Left',
                    '${m.minutesLeft} min'),
                _infoRow(Icons.payments_outlined, 'Price',
                    'RM ${m.price.toStringAsFixed(2)}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor:
                  m.isFree ? StatusBadge.busyColor : StatusBadge.freeColor,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _toggleStatus,
            icon: const Icon(Icons.swap_horiz),
            label: Text(m.isFree ? 'Mark as BUSY' : 'Mark as FREE'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete Machine'),
          ),
        ],
      ),
    );
  }
}
