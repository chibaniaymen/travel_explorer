import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';

const _starterChecklist = [
  'Passport / ID',
  'Visa requirements checked',
  'Travel insurance',
  'Bank card + some cash',
  'Phone charger and plug adapter',
];

/// Create a trip, or edit one ([trip] given).
/// When opened without a [country] (the My Trips button) the destination is
/// chosen in a searchable list.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.country, this.trip});

  final Country? country;
  final Trip? trip;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  late final TextEditingController _notes;
  Country? _country;
  DateTimeRange? _range;
  bool _starter = true;

  bool get _editing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _country = widget.country ??
        (trip == null
            ? null
            : context.read<CountriesProvider>().byCode(trip.countryCode));
    _range = trip == null
        ? null
        : DateTimeRange(start: trip.start, end: trip.end);
    _notes = TextEditingController(text: trip?.notes ?? '');
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String? get _code => widget.trip?.countryCode ?? _country?.code;
  String? get _name => widget.trip?.countryName ?? _country?.name;

  bool get _canSave => _code != null && _range != null;

  /// Calendar days (UTC avoids the 23h / 25h days of daylight saving).
  int _nights(DateTimeRange r) => DateTime.utc(r.end.year, r.end.month, r.end.day)
      .difference(DateTime.utc(r.start.year, r.start.month, r.start.day))
      .inDays;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _range,
    );
    if (picked == null || !mounted) return;
    setState(() => _range = picked);
  }

  Future<void> _save() async {
    final range = _range;
    final code = _code;
    final name = _name;
    if (range == null || code == null || name == null) return;

    final trips = context.read<TripsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    await trips.save(Trip(
      id: widget.trip?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      countryCode: code,
      countryName: name,
      start: range.start,
      end: range.end,
      notes: _notes.text.trim(),
      checklist: (_starter && !_editing)
          ? [for (final t in _starterChecklist) ChecklistItem(title: t)]
          : const [],
    ));

    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_editing ? 'Trip updated' : 'Trip saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final range = _range;
    final countries = context.watch<CountriesProvider>().countries;
    final fixedDestination = widget.country != null || _editing;

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit trip' : 'Plan a trip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (fixedDestination)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(_name ?? ''),
              subtitle: const Text('Destination'),
            )
          else
            DropdownMenu<Country>(
              expandedInsets: EdgeInsets.zero,
              label: const Text('Destination'),
              enableFilter: true,
              requestFocusOnTap: true,
              dropdownMenuEntries: [
                for (final c in countries)
                  DropdownMenuEntry<Country>(value: c, label: c.name),
              ],
              onSelected: (c) => setState(() => _country = c),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range),
            label: Text(
              range == null
                  ? 'Choose the dates'
                  : '${formatDate(range.start)} → ${formatDate(range.end)}',
            ),
          ),
          if (range != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${_nights(range)} night(s)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          if (!_editing)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start with a packing checklist'),
              subtitle: const Text('Passport, insurance, charger...'),
              value: _starter,
              onChanged: (v) => setState(() => _starter = v),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _canSave ? _save : null,
            icon: const Icon(Icons.check),
            label: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
