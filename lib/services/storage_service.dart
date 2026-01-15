import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theatre_booking_app/models/seat.dart';
import 'package:theatre_booking_app/models/user.dart';

class StorageService {
  static const String _seatsKey = 'theatre_seats';
  static const String _usersKey = 'theatre_users';
  static const String _bookingsKey = 'theatre_bookings';

  // Initialize default seats if not exists
  static List<Seat> getDefaultSeats() {
    List<Seat> seats = [];
    // Create 10 rows with 12 seats each
    for (int row = 1; row <= 10; row++) {
      for (int number = 1; number <= 12; number++) {
        SeatStatus status = SeatStatus.available;
        
        // Mark some seats as blocked (first row, last 2 seats)
        if (row == 1 && number >= 11) {
          status = SeatStatus.blocked;
        }
        
        // Mark some seats as handicapped (row 5, seats 1-2)
        if (row == 5 && (number == 1 || number == 2)) {
          status = SeatStatus.handicapped;
        }
        
        seats.add(Seat(
          row: row,
          number: number,
          status: status,
        ));
      }
    }
    return seats;
  }

  Future<List<Seat>> loadSeats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seatsJson = prefs.getString(_seatsKey);
      
      if (seatsJson == null) {
        // Initialize with default seats
        final defaultSeats = getDefaultSeats();
        await saveSeats(defaultSeats);
        return defaultSeats;
      }
      
      final List<dynamic> seatsList = json.decode(seatsJson);
      return seatsList.map((json) => Seat.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      // If error, return default seats
      return getDefaultSeats();
    }
  }

  Future<void> saveSeats(List<Seat> seats) async {
    final prefs = await SharedPreferences.getInstance();
    final seatsJson = json.encode(seats.map((seat) => seat.toJson()).toList());
    await prefs.setString(_seatsKey, seatsJson);
  }

  Future<List<User>> loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      
      if (usersJson == null) {
        return [];
      }
      
      final List<dynamic> usersList = json.decode(usersJson);
      return usersList.map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = json.encode(users.map((user) => user.toJson()).toList());
    await prefs.setString(_usersKey, usersJson);
  }

  Future<void> addUser(User user) async {
    final users = await loadUsers();
    users.add(user);
    await saveUsers(users);
  }

  Future<User?> findUserByEmail(String email) async {
    final users = await loadUsers();
    try {
      return users.firstWhere((user) => user.email == email);
    } catch (e) {
      return null;
    }
  }
}

