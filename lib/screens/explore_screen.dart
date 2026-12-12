import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/filter_bar.dart';
import 'my_trips_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountriesProvider>();
    final favCount = context.watch<FavoritesProvider>().count;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () =>
                context.read<ThemeProvider>().toggle(isDark: isDark),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'My Trips',
              icon: Badge.count(
                count: favCount,
                isLabelVisible: favCount > 0,
                child: const Icon(Icons.favorite),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyTripsScreen()),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const FilterBar(),
          Expanded(child: _buildBody(context, countries)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, CountriesProvider p) {
    switch (p.status) {
      case Status.loading:
        return const Center(child: CircularProgressIndicator());

      case Status.error:
        {
          final e = p.error;
          return ErrorView(
            message: e?.message ?? 'Something went wrong',
            onRetry: (e?.canRetry ?? true)
                ? () => context.read<CountriesProvider>().load()
                : null,
          );
        }

      case Status.done:
        {
          final list = p.filtered;
          return RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: list.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('No country matches your filters')),
                    ],
                  )
                : GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      childAspectRatio: 0.9,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) => CountryCard(
                      key: ValueKey(list[i].code),
                      country: list[i],
                    ),
                  ),
          );
        }
    }
  }

  Future<void> _refresh(BuildContext context) async {
    final provider = context.read<CountriesProvider>();
    final messenger = ScaffoldMessenger.of(context);
    await provider.load(refresh: true);
    final msg = provider.refreshError;
    if (msg != null) {
      messenger.showSnackBar(SnackBar(content: Text('Refresh failed: $msg')));
    }
  }
}
