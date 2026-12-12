/// One line of a trip's packing / to-do list.
class ChecklistItem {
  const ChecklistItem({required this.title, this.done = false});

  final String title;
  final bool done;

  ChecklistItem copyWith({bool? done}) =>
      ChecklistItem(title: title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'title': title, 'done': done};

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
      );
}

enum TripPhase { upcoming, ongoing, past }

/// A planned trip (destination, dates, notes, checklist). Saved as JSON.
class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.start,
    required this.end,
    this.notes = '',
    this.checklist = const [],
  });

  final String id;
  final String countryCode;
  final String countryName; // stored so the trip still displays offline
  final DateTime start;
  final DateTime end;
  final String notes;
  final List<ChecklistItem> checklist;

  Trip copyWith({List<ChecklistItem>? checklist}) => Trip(
        id: id,
        countryCode: countryCode,
        countryName: countryName,
        start: start,
        end: end,
        notes: notes,
        checklist: checklist ?? this.checklist,
      );

  /// Calendar days only (UTC avoids the 23h/25h days of daylight saving).
  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  /// Number of nights (end - start).
  int get nights => _day(end).difference(_day(start)).inDays;

  /// Number of days, both ends included.
  int get totalDays => nights + 1;

  /// Days from [now] until the start (negative once started).
  int daysUntil(DateTime now) => _day(start).difference(_day(now)).inDays;

  TripPhase phaseAt(DateTime now) {
    final today = _day(now);
    if (today.isBefore(_day(start))) return TripPhase.upcoming;
    if (today.isAfter(_day(end))) return TripPhase.past;
    return TripPhase.ongoing;
  }

  /// Day number during the trip (1 = first day), only meaningful if ongoing.
  int dayNumberAt(DateTime now) => _day(now).difference(_day(start)).inDays + 1;

  int get doneCount => checklist.where((i) => i.done).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'notes': notes,
        'checklist': checklist.map((i) => i.toJson()).toList(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryCode: json['countryCode'] as String,
        countryName: json['countryName'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        notes: json['notes'] as String? ?? '',
        // trips saved by an older version have no checklist
        checklist: (json['checklist'] as List? ?? [])
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
