import 'package:flutter/material.dart';
import 'package:theatre_booking_app/models/seat.dart';

class SeatWidget extends StatelessWidget {
  final Seat seat;
  final bool isSelected;
  final VoidCallback onTap;

  const SeatWidget({
    super.key,
    required this.seat,
    required this.isSelected,
    required this.onTap,
  });

  Color _getSeatColor() {
    if (isSelected) {
      return Colors.blue;
    }
    
    switch (seat.status) {
      case SeatStatus.available:
        return Colors.green;
      case SeatStatus.reserved:
        return Colors.red;
      case SeatStatus.blocked:
        return Colors.grey;
      case SeatStatus.handicapped:
        return Colors.orange;
    }
  }

  IconData _getSeatIcon() {
    switch (seat.status) {
      case SeatStatus.available:
        return Icons.event_seat;
      case SeatStatus.reserved:
        return Icons.event_seat;
      case SeatStatus.blocked:
        return Icons.block;
      case SeatStatus.handicapped:
        return Icons.accessible;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isClickable = seat.isAvailable;
    
    return Tooltip(
      message: _getTooltipMessage(),
      child: GestureDetector(
        onTap: isClickable ? onTap : null,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _getSeatColor(),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 2,
            ),
            boxShadow: isClickable
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            _getSeatIcon(),
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    );
  }

  String _getTooltipMessage() {
    if (isSelected) {
      return 'Selected - Row ${seat.row}, Seat ${seat.number}';
    }
    
    switch (seat.status) {
      case SeatStatus.available:
        return 'Available - Row ${seat.row}, Seat ${seat.number}';
      case SeatStatus.reserved:
        return 'Reserved by ${seat.reservedBy ?? "Unknown"} - Row ${seat.row}, Seat ${seat.number}';
      case SeatStatus.blocked:
        return 'Blocked - Row ${seat.row}, Seat ${seat.number}';
      case SeatStatus.handicapped:
        return 'Handicapped Reserved - Row ${seat.row}, Seat ${seat.number}';
    }
  }
}

