import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/status.dart';
import '../providers/budget_provider.dart';
import '../providers/loadable.dart';
import '../services/currency_service.dart';
import '../utils/format.dart';
import 'error_view.dart';
import 'section_card.dart';

/// PERSONAL TWIST: daily budget in the home currency -> destination currency.
class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key, required this.country});

  final Country country;

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  late final TextEditingController _daily;

  static String _text(double v) => v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    final budget = context.read<BudgetProvider>();
    _daily = TextEditingController(text: _text(budget.daily));
    final target = widget.country.currencyCode;
    if (target != null) budget.loadQuote(target);
  }

  @override
  void dispose() {
    _daily.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.country.currencyCode;
    if (target == null) {
      return const SectionCard(
        title: 'Trip budget',
        icon: Icons.payments_outlined,
        child: Text('No currency known for this country.'),
      );
    }

    final budget = context.watch<BudgetProvider>();
    final quote = budget.quoteFor(target);
    final home = budget.currencies.containsKey(budget.home)
        ? budget.home
        : budget.currencies.keys.first;

    return SectionCard(
      title: 'Trip budget',
      icon: Icons.payments_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButton<String>(
            isExpanded: true,
            value: home,
            items: [
              for (final entry in budget.currencies.entries)
                DropdownMenuItem(
                  value: entry.key,
                  child: Text(
                    '${entry.key} · ${entry.value}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (code) {
              if (code == null) return;
              final read = context.read<BudgetProvider>();
              read.setHome(code);
              read.loadQuote(target);
            },
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _daily,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Per day',
                    suffixText: home,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) {
                    final value = double.tryParse(v.replaceAll(',', '.'));
                    if (value != null && value > 0) {
                      context.read<BudgetProvider>().setDaily(value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'One day less',
                onPressed: budget.days > 1
                    ? () => context.read<BudgetProvider>().setDays(budget.days - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('${budget.days} d'),
              IconButton(
                tooltip: 'One day more',
                onPressed: budget.days < 365
                    ? () => context.read<BudgetProvider>().setDays(budget.days + 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _result(context, budget, quote, home, target),
        ],
      ),
    );
  }

  Widget _result(BuildContext context, BudgetProvider budget,
      Loadable<Quote> quote, String home, String target) {
    switch (quote.status) {
      case Status.loading:
        return const Center(child: CircularProgressIndicator());
      case Status.error:
        final error = quote.error;
        return ErrorView(
          message: error?.message ?? 'Exchange rate unavailable',
          onRetry: (error?.canRetry ?? false)
              ? () => context
                  .read<BudgetProvider>()
                  .loadQuote(target, force: true)
              : null,
        );
      case Status.done:
        final q = quote.data!;
        final perDay = budget.daily * q.rate;
        final total = perDay * budget.days;
        final textTheme = Theme.of(context).textTheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${formatMoney(budget.daily)} $home / day ≈ '
                '${formatMoney(perDay)} $target'),
            const SizedBox(height: 4),
            Text(
              'Trip total: ${formatMoney(total)} $target',
              style: textTheme.titleLarge,
            ),
            Text(
              '(${formatMoney(budget.daily * budget.days)} $home for '
              '${budget.days} days)',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Text(
              '1 $home = ${q.rate.toStringAsFixed(4)} $target · ${q.source}'
              '${q.date != null ? ' · ${q.date}' : ''}',
              style: textTheme.bodySmall,
            ),
          ],
        );
    }
  }
}
