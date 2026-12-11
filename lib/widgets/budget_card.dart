import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';
import 'error_view.dart';

/// PERSONAL TWIST: "Trip budget".
/// Converts a daily budget (in your home currency) into the destination's
/// currency with Frankfurter. If the currency is not supported (e.g. TND),
/// a clear message is shown instead of a crash.
class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key, required this.country});

  final Country country;

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  final _service = CurrencyService();
  final _dailyCtrl = TextEditingController(text: '100');
  final _daysCtrl = TextEditingController(text: '7');

  Map<String, String>? _supported;
  String _home = 'EUR';
  double? _rate;
  bool _loading = true;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _dailyCtrl.dispose();
    _daysCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final target = widget.country.currencyCode;
    try {
      final supported = await _service.fetchSupported();
      double? rate;
      if (target != null && supported.containsKey(target)) {
        rate = await _service.fetchRate(from: _home, to: target);
      }
      if (!mounted) return;
      setState(() {
        _supported = supported;
        _rate = rate;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ApiException.from(e);
        _loading = false;
      });
    }
  }

  void _reload() {
    setState(() {
      _loading = true;
      _error = null;
      _rate = null;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Trip budget', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _body(),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    final target = widget.country.currencyCode;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return ErrorView(
        message: error.message,
        onRetry: error.canRetry ? _reload : null,
      );
    }
    if (target == null) {
      return const Text('No currency data for this country.');
    }
    final supported = _supported ?? {};
    if (!supported.containsKey(target)) {
      return Text('$target is not supported by Frankfurter, '
          'so no conversion is available for this country.');
    }
    final rate = _rate;
    if (rate == null) return const SizedBox.shrink();

    final daily = double.tryParse(_dailyCtrl.text.replaceAll(',', '.'));
    final days = int.tryParse(_daysCtrl.text);
    final codes = supported.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _dailyCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Daily budget',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            DropdownButton<String>(
              value: _home,
              items: [
                for (final c in codes)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) {
                if (v == null) return;
                _home = v;
                _reload();
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 140,
          child: TextField(
            controller: _daysCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Days',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 12),
        Text('1 $_home = ${rate.toStringAsFixed(4)} $target'),
        if (daily != null)
          Text(
            '${daily.toStringAsFixed(2)} $_home / day ≈ '
            '${(daily * rate).toStringAsFixed(2)} $target / day',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        if (daily != null && days != null && days > 0)
          Text('Trip total ($days days): '
              '${(daily * days).toStringAsFixed(2)} $_home ≈ '
              '${(daily * days * rate).toStringAsFixed(2)} $target'),
      ],
    );
  }
}
