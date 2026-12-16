// Owner: Faiz — reusable MachineCard, used on Home and About (Pinned Machines).
import 'package:flutter/material.dart';

import '../models/laundry_machine.dart';
import 'status_badge.dart';

class MachineCard extends StatelessWidget {
  final LaundryMachine machine;
  final VoidCallback? onTap;
  final VoidCallback? onFavouriteToggle;

  const MachineCard({
    super.key,
    required this.machine,
    this.onTap,
    this.onFavouriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bool isWasher = machine.type == 'Washer';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            children: [
              // Washer / dryer icon
              CircleAvatar(
                radius: 24,
                backgroundColor: colors.primaryContainer,
                child: Icon(
                  isWasher ? Icons.local_laundry_service : Icons.dry_cleaning,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              // Name, mahallah, type and price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      machine.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      machine.mahallah,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${machine.type} • RM ${machine.price.toStringAsFixed(2)}',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge(machine: machine),
                  ],
                ),
              ),
              // Favourite star
              IconButton(
                tooltip: machine.isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: onFavouriteToggle,
                icon: Icon(
                  machine.isFavourite ? Icons.star : Icons.star_border,
                  color: machine.isFavourite ? Colors.amber : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
