import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/format.dart';
import '../widgets/country_card.dart';
import '../widgets/country_grid.dart';
import '../widgets/error_view.dart';
import '../widgets/filter_bar.dart';
import '../widgets/offline_banner.dart';
import 'detail_screen.dart';

/// Grid of countries: loading skeleton / error / offline banner / results.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountriesProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset('assets/icon.png', width: 32, height: 32),
            ),
            const SizedBox(width: 10),
            const Text('Travel Explorer'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Surprise me',
            icon: const Icon(Icons.casino_outlined),
            onPressed: p.status == Status.done
                ? () => _surprise(context, p, favorites)
                : null,
          ),
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () =>
                context.read<ThemeProvider>().toggle(isDark: isDark),
          ),
        ],
      ),
      body: switch (p.status) {
        Status.loading => const SkeletonGrid(),
        Status.error => ErrorView(
            message: p.error?.message ?? 'Something went wrong',
            onRetry: (p.error?.canRetry ?? true)
                ? () => context.read<CountriesProvider>().load()
                : null,
          ),
        Status.done => _Results(provider: p, favorites: favorites),
      },
    );
  }

  /// Opens a random country among the ones currently shown.
  void _surprise(
      BuildContext context, CountriesProvider p, FavoritesProvider favorites) {
    final list = p.visible(favorites.isFavorite);
    if (list.isEmpty) return;
    final country = list[Random().nextInt(list.length)];
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.provider, required this.favorites});

  final CountriesProvider provider;
  final FavoritesProvider favorites;

  @override
  Widget build(BuildContext context) {
    final list = provider.visible(favorites.isFavorite);
    final banner = provider.notice ?? provider.refreshError;
    final updated = provider.lastUpdated;

    return Column(
      children: [
        if (banner != null) OfflineBanner(message: banner),
        const FilterBar(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(
            children: [
              Text('${list.length} countries',
                  style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              if (updated != null)
                Text(
                  'Updated ${timeAgo(DateTime.now().difference(updated))}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                context.read<CountriesProvider>().load(refresh: true),
            child: list.isEmpty
                ? ListView(
                    // a scrollable child is needed for pull to refresh
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('No country matches your filters')),
                    ],
                  )
                : GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate: countryGridDelegate,
                    itemCount: list.length,
                    itemBuilder: (context, i) => CountryCard(
                      key: ValueKey(list[i].code),
                      country: list[i],
                      heroTag: 'flag-${list[i].code}',
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
