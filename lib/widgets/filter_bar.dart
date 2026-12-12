import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';

/// Search field + region filter + sort + favorites-only (MS-02, MS-03).
/// The state lives in CountriesProvider; this widget only reads (to show)
/// and calls setters (to do).
class FilterBar extends StatefulWidget {
  const FilterBar({super.key});

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  late final TextEditingController _controller;

  static const _sortLabels = {
    SortOption.name: 'Name',
    SortOption.population: 'Population',
    SortOption.area: 'Area',
  };

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: context.read<CountriesProvider>().query);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountriesProvider>();
    final regions = p.regions;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            onChanged: (v) => context.read<CountriesProvider>().setQuery(v),
            decoration: InputDecoration(
              hintText: 'Search a country',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: p.query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        context.read<CountriesProvider>().setQuery('');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: regions.contains(p.region) ? p.region : null,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All regions'),
                    ),
                    for (final r in regions)
                      DropdownMenuItem<String?>(value: r, child: Text(r)),
                  ],
                  onChanged: (v) =>
                      context.read<CountriesProvider>().setRegion(v),
                ),
              ),
              const SizedBox(width: 12),
              FilterChip(
                avatar: const Icon(Icons.favorite, size: 18),
                label: const Text('Favorites'),
                selected: p.favoritesOnly,
                onSelected: (v) =>
                    context.read<CountriesProvider>().setFavoritesOnly(v),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('Sort by'),
                const SizedBox(width: 8),
                for (final entry in _sortLabels.entries) ...[
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: p.sort == entry.key,
                    onSelected: (_) =>
                        context.read<CountriesProvider>().setSort(entry.key),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
