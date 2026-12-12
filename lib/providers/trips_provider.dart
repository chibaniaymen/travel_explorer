import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

/// Planned trips and their checklists, saved as JSON (PE-01, PE-02).
class TripsProvider extends ChangeNotifier {
  static const _key = 'trips';

  List<Trip> _trips = [];

  /// Sorted by start date.
  List<Trip> get trips =>
      List<Trip>.from(_trips)..sort((a, b) => a.start.compareTo(b.start));

  Trip? byId(String id) {
    for (final t in _trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        _trips = (jsonDecode(raw) as List)
            .map((e) => Trip.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      _trips = []; // corrupted data: start clean instead of crashing
    }
    notifyListeners();
  }

  /// Adds a trip, or replaces the one with the same id (edit).
  /// Editing the dates / notes keeps the checklist.
  Future<void> save(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) {
      _trips.add(trip);
    } else {
      _trips[index] = trip.copyWith(checklist: _trips[index].checklist);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _trips.removeWhere((t) => t.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- checklist ----------------------------------------------------------

  Future<void> addItem(String tripId, String title) async {
    final text = title.trim();
    if (text.isEmpty) return;
    _update(
        tripId,
        (t) => t.copyWith(
            checklist: [...t.checklist, ChecklistItem(title: text)]));
    await _persist();
  }

  Future<void> toggleItem(String tripId, int index) async {
    _update(tripId, (t) {
      if (index < 0 || index >= t.checklist.length) return t;
      final items = List<ChecklistItem>.from(t.checklist);
      items[index] = items[index].copyWith(done: !items[index].done);
      return t.copyWith(checklist: items);
    });
    await _persist();
  }

  Future<void> removeItem(String tripId, int index) async {
    _update(tripId, (t) {
      if (index < 0 || index >= t.checklist.length) return t;
      final items = List<ChecklistItem>.from(t.checklist)..removeAt(index);
      return t.copyWith(checklist: items);
    });
    await _persist();
  }

  void _update(String id, Trip Function(Trip) change) {
    final i = _trips.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _trips[i] = change(_trips[i]);
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(_trips.map((t) => t.toJson()).toList()),
      );
    } catch (_) {
      // the change stays in memory until the app is closed
    }
  }
}
