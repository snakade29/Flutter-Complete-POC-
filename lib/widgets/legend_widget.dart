import 'package:flutter/material.dart';
import 'package:theatre_booking_app/models/seat.dart';

class LegendWidget extends StatelessWidget {
  const LegendWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          _LegendItem(
            color: Colors.green,
            icon: Icons.event_seat,
            label: 'Available',
          ),
          _LegendItem(
            color: Colors.blue,
            icon: Icons.event_seat,
            label: 'Selected',
          ),
          _LegendItem(
            color: Colors.red,
            icon: Icons.event_seat,
            label: 'Reserved',
          ),
          _LegendItem(
            color: Colors.orange,
            icon: Icons.accessible,
            label: 'Handicapped',
          ),
          _LegendItem(
            color: Colors.grey,
            icon: Icons.block,
            label: 'Blocked',
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;

  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

