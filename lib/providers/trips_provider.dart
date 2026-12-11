import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

/// Planned trips, saved as JSON with shared_preferences (PE-01, PE-02).
class TripsProvider extends ChangeNotifier {
  static const _key = 'trips';

  List<Trip> _trips = [];

  /// Sorted by start date.
  List<Trip> get trips =>
      List<Trip>.from(_trips)..sort((a, b) => a.start.compareTo(b.start));

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        _trips = (jsonDecode(raw) as List)
            .map((e) => Trip.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _trips = []; // corrupted data: start clean instead of crashing
      }
    }
    notifyListeners();
  }

  /// Adds a trip, or replaces the one with the same id (edit).
  Future<void> save(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) {
      _trips.add(trip);
    } else {
      _trips[index] = trip;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_trips.map((t) => t.toJson()).toList()),
    );
  }
}
