import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:theatre_booking_app/models/seat.dart';
import 'package:theatre_booking_app/providers/booking_provider.dart';
import 'package:theatre_booking_app/widgets/seat_widget.dart';
import 'package:theatre_booking_app/widgets/legend_widget.dart';

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({super.key});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final _nameController = TextEditingController();
  bool _showNameDialog = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleBooking() async {
    final provider = Provider.of<BookingProvider>(context, listen: false);
    
    if (provider.selectedSeats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one seat'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (provider.isLoggedIn) {
      // User is registered, proceed with booking
      await provider.reserveSeats(null);
      if (mounted) {
        _showSuccessDialog();
      }
    } else {
      // Guest user, ask for name
      _showNameDialog = true;
      if (mounted) {
        _showGuestNameDialog();
      }
    }
  }

  void _showGuestNameDialog() {
    _nameController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Your Name'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter your name for booking',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showNameDialog = false;
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_nameController.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _showNameDialog = false;
                
                final provider = Provider.of<BookingProvider>(context, listen: false);
                await provider.reserveSeats(_nameController.text.trim());
                
                if (mounted) {
                  _showSuccessDialog();
                }
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    final provider = Provider.of<BookingProvider>(context, listen: false);
    final count = provider.selectedSeats.length;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Booking Successful!'),
          ],
        ),
        content: Text(
          'You have successfully reserved $count seat${count > 1 ? 's' : ''}.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.clearSelection();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Seats'),
        actions: [
          Consumer<BookingProvider>(
            builder: (context, provider, _) {
              if (provider.selectedSeats.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Chip(
                      label: Text('${provider.selectedSeats.length} selected'),
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, _) {
          if (provider.seats.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Legend
              const LegendWidget(),
              
              // Screen indicator
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'SCREEN',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    color: Colors.grey[800],
                  ),
                ),
              ),
              
              // Seat grid
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Row labels and seats
                      ...List.generate(provider.totalRows, (rowIndex) {
                        final row = rowIndex + 1;
                        final seats = provider.getSeatsByRow(row);
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Row label
                              SizedBox(
                                width: 40,
                                child: Text(
                                  'Row $row',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Seats
                              Wrap(
                                spacing: 4,
                                children: seats.map((seat) {
                                  final isSelected = provider.selectedSeats.any(
                                    (s) => s.row == seat.row && s.number == seat.number,
                                  );
                                  
                                  return SeatWidget(
                                    seat: seat,
                                    isSelected: isSelected,
                                    onTap: () => provider.toggleSeatSelection(seat),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              
              // Bottom action bar
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Selected: ${provider.selectedSeats.length} seat(s)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (provider.isLoggedIn)
                            Text(
                              'Booked as: ${provider.currentUser?.name}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            )
                          else
                            Text(
                              'Guest booking',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.orange,
                                  ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _handleBooking,
                      icon: const Icon(Icons.check),
                      label: const Text('Confirm Booking'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

