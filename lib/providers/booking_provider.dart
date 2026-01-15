import 'package:flutter/foundation.dart';
import 'package:theatre_booking_app/models/seat.dart';
import 'package:theatre_booking_app/models/user.dart';
import 'package:theatre_booking_app/services/storage_service.dart';

class BookingProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  
  List<Seat> _seats = [];
  List<User> _users = [];
  User? _currentUser;
  List<Seat> _selectedSeats = [];

  List<Seat> get seats => _seats;
  List<User> get users => _users;
  User? get currentUser => _currentUser;
  List<Seat> get selectedSeats => _selectedSeats;

  bool get isLoggedIn => _currentUser != null;

  Future<void> loadData() async {
    _seats = await _storage.loadSeats();
    _users = await _storage.loadUsers();
    notifyListeners();
  }

  Future<void> registerUser(String name, String email, String phone) async {
    final existingUser = await _storage.findUserByEmail(email);
    if (existingUser != null) {
      throw Exception('User with this email already exists. Please login instead.');
    }

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      phone: phone,
      registeredAt: DateTime.now(),
    );

    await _storage.addUser(user);
    _users = await _storage.loadUsers();
    _currentUser = user;
    notifyListeners();
  }

  Future<void> loginUser(String email) async {
    final user = await _storage.findUserByEmail(email);
    if (user == null) {
      throw Exception('User not found. Please register first.');
    }
    _currentUser = user;
    notifyListeners();
  }

  void loginAsGuest() {
    _currentUser = null;
    notifyListeners();
  }

  void loginAsUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  void toggleSeatSelection(Seat seat) {
    if (!seat.isAvailable) return;

    if (_selectedSeats.contains(seat)) {
      _selectedSeats.remove(seat);
    } else {
      _selectedSeats.add(seat);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedSeats.clear();
    notifyListeners();
  }

  Future<void> reserveSeats(String? userName) async {
    if (_selectedSeats.isEmpty) return;

    final name = userName ?? _currentUser?.name ?? 'Guest';
    
    for (var seat in _selectedSeats) {
      final index = _seats.indexWhere(
        (s) => s.row == seat.row && s.number == seat.number,
      );
      if (index != -1) {
        _seats[index].status = SeatStatus.reserved;
        _seats[index].reservedBy = name;
        _seats[index].reservedAt = DateTime.now();
      }
    }

    await _storage.saveSeats(_seats);
    _selectedSeats.clear();
    notifyListeners();
  }

  List<Seat> getSeatsByRow(int row) {
    return _seats.where((seat) => seat.row == row).toList()
      ..sort((a, b) => a.number.compareTo(b.number));
  }

  int get totalRows {
    if (_seats.isEmpty) return 0;
    return _seats.map((s) => s.row).reduce((a, b) => a > b ? a : b);
  }

  int getSeatsPerRow() {
    if (_seats.isEmpty) return 0;
    final firstRow = _seats.first.row;
    return _seats.where((s) => s.row == firstRow).length;
  }
}

