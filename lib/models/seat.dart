enum SeatStatus {
  available,
  reserved,
  blocked,
  handicapped,
}

class Seat {
  final int row;
  final int number;
  SeatStatus status;
  String? reservedBy;
  DateTime? reservedAt;

  Seat({
    required this.row,
    required this.number,
    this.status = SeatStatus.available,
    this.reservedBy,
    this.reservedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'row': row,
      'number': number,
      'status': status.name,
      'reservedBy': reservedBy,
      'reservedAt': reservedAt?.toIso8601String(),
    };
  }

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      row: json['row'] as int,
      number: json['number'] as int,
      status: SeatStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SeatStatus.available,
      ),
      reservedBy: json['reservedBy'] as String?,
      reservedAt: json['reservedAt'] != null
          ? DateTime.parse(json['reservedAt'] as String)
          : null,
    );
  }

  bool get isAvailable => status == SeatStatus.available;
  bool get isReserved => status == SeatStatus.reserved;
  bool get isBlocked => status == SeatStatus.blocked;
  bool get isHandicapped => status == SeatStatus.handicapped;
}

