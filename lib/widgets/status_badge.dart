// Owner: Danish — E8 Status badge (FREE / BUSY · 25 min).
import 'package:flutter/material.dart';

import '../models/laundry_machine.dart';

class StatusBadge extends StatelessWidget {
  final LaundryMachine machine;

  
  final bool large;

  const StatusBadge({super.key, required this.machine, this.large = false});

  static const Color freeColor = Color(0xFF2E7D32); // green
  static const Color busyColor = Color(0xFFC62828); // red

  @override
  Widget build(BuildContext context) {
    final Color color = machine.isFree ? freeColor : busyColor;
    final String label = machine.isFree
        ? 'FREE'
        : 'BUSY · ${machine.minutesLeft} min';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 14 : 8,
        vertical: large ? 6 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            machine.isFree ? Icons.check_circle : Icons.timelapse,
            size: large ? 18 : 13,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: large ? 14 : 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
