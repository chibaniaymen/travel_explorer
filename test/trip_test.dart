import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/trip.dart';

Trip trip({DateTime? start, DateTime? end, List<ChecklistItem>? checklist}) =>
    Trip(
      id: '1',
      countryCode: 'TN',
      countryName: 'Tunisia',
      start: start ?? DateTime(2026, 7, 1),
      end: end ?? DateTime(2026, 7, 8),
      checklist: checklist ?? const [],
    );

void main() {
  test('nights and total days', () {
    final t = trip();
    expect(t.nights, 7);
    expect(t.totalDays, 8);
  });

  test('a one day trip has 0 nights', () {
    final t = trip(start: DateTime(2026, 7, 1), end: DateTime(2026, 7, 1));
    expect(t.nights, 0);
    expect(t.totalDays, 1);
  });

  test('nights are right across the daylight saving change', () {
    final t = trip(start: DateTime(2026, 3, 28), end: DateTime(2026, 3, 30));
    expect(t.nights, 2);
  });

  group('phases', () {
    final t = trip(); // 1 July -> 8 July

    test('upcoming', () {
      final now = DateTime(2026, 6, 20, 15);
      expect(t.phaseAt(now), TripPhase.upcoming);
      expect(t.daysUntil(now), 11);
    });

    test('ongoing, including the first and the last day', () {
      expect(t.phaseAt(DateTime(2026, 7, 1, 8)), TripPhase.ongoing);
      expect(t.phaseAt(DateTime(2026, 7, 8, 23)), TripPhase.ongoing);
      expect(t.dayNumberAt(DateTime(2026, 7, 3)), 3);
    });

    test('past', () {
      expect(t.phaseAt(DateTime(2026, 7, 9)), TripPhase.past);
    });
  });

  group('JSON', () {
    test('round trip keeps the checklist', () {
      final t = trip(checklist: const [
        ChecklistItem(title: 'Passport', done: true),
        ChecklistItem(title: 'Charger'),
      ]);
      final copy = Trip.fromJson(t.toJson());

      expect(copy.id, '1');
      expect(copy.countryName, 'Tunisia');
      expect(copy.start, t.start);
      expect(copy.end, t.end);
      expect(copy.checklist.length, 2);
      expect(copy.checklist.first.done, true);
      expect(copy.checklist.last.title, 'Charger');
      expect(copy.doneCount, 1);
    });

    test('a trip saved by an older version (no checklist) still loads', () {
      final copy = Trip.fromJson({
        'id': '2',
        'countryCode': 'FR',
        'countryName': 'France',
        'start': '2026-07-01T00:00:00.000',
        'end': '2026-07-05T00:00:00.000',
      });

      expect(copy.checklist, isEmpty);
      expect(copy.notes, '');
    });
  });
}
