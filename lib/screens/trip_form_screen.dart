import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';

/// Plan a trip (destination, dates, notes) or edit an existing one (PE-01).
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({
    super.key,
    required this.countryCode,
    required this.countryName,
    this.trip,
  });

  final String countryCode;
  final String countryName;
  final Trip? trip; // null = new trip

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  late final TextEditingController _notes;
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    _notes = TextEditingController(text: t?.notes ?? '');
    if (t != null) _range = DateTimeRange(start: t.start, end: t.end);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  Future<void> _save() async {
    final range = _range;
    if (range == null) return;

    final trip = Trip(
      id: widget.trip?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      countryCode: widget.countryCode,
      countryName: widget.countryName,
      start: range.start,
      end: range.end,
      notes: _notes.text.trim(),
    );
    await context.read<TripsProvider>().save(trip);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trip == null ? 'Plan a trip' : 'Edit trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.place),
            title: const Text('Destination'),
            subtitle: Text(widget.countryName),
          ),
          ListTile(
            leading: const Icon(Icons.date_range),
            title: const Text('Dates'),
            subtitle: Text(range == null
                ? 'Tap to choose'
                : '${formatDate(range.start)} → ${formatDate(range.end)}'),
            onTap: _pickDates,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: range == null ? null : _save,
            child: const Text('Save trip'),
          ),
        ],
      ),
    );
  }
}
