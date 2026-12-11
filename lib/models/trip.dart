/// A planned trip (destination, dates, notes). Saved as JSON.
class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.start,
    required this.end,
    this.notes = '',
  });

  final String id;
  final String countryCode;
  final String countryName; // stored so the trip still displays offline
  final DateTime start;
  final DateTime end;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'notes': notes,
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryCode: json['countryCode'] as String,
        countryName: json['countryName'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        notes: json['notes'] as String? ?? '',
      );
}
