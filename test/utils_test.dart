import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/utils/format.dart';
import 'package:travel_explorer/utils/stats.dart';

import 'helpers.dart';

void main() {
  group('format', () {
    test('formatNumber groups the thousands', () {
      expect(formatNumber(11818618), '11 818 618');
      expect(formatNumber(999), '999');
    });

    test('formatCompact', () {
      expect(formatCompact(1417000000), '1.4 B');
      expect(formatCompact(83200000), '83.2 M');
      expect(formatCompact(5400), '5.4 k');
      expect(formatCompact(12), '12');
    });

    test('formatMoney', () {
      expect(formatMoney(3.14159), '3.14');
      expect(formatMoney(12345.6), '12 346');
    });

    test('formatDate pads the day and the month', () {
      expect(formatDate(DateTime(2026, 3, 5)), '05/03/2026');
    });

    test('timeAgo', () {
      expect(timeAgo(const Duration(seconds: 20)), 'just now');
      expect(timeAgo(const Duration(minutes: 12)), '12 min ago');
      expect(timeAgo(const Duration(hours: 3)), '3 h ago');
      expect(timeAgo(const Duration(days: 2)), '2 days ago');
    });
  });

  group('stats', () {
    final list = [
      country('A', 'Africa', population: 100, area: 10),
      country('B', 'Africa', population: 300, area: 20),
      country('C', 'Europe', population: 1000, area: null),
    ];

    test('regionStats groups and sorts by population', () {
      final stats = regionStats(list);

      expect(stats.first.region, 'Europe');
      expect(stats.last.region, 'Africa');
      expect(stats.last.countries, 2);
      expect(stats.last.population, 400);
      expect(stats.last.area, 30);
    });

    test('topBy skips countries without a value', () {
      final top = topBy(list, (c) => c.areaKm2);

      expect(top.map((c) => c.code), ['B', 'A']); // C has no area
    });

    test('topBy respects n', () {
      expect(topBy(list, (c) => c.population, n: 1).single.code, 'C');
    });
  });
}
