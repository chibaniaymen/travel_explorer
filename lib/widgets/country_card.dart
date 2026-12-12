import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';
import '../utils/format.dart';
import 'flag_image.dart';

/// Reusable grid card: flag, name, capital, favorite heart (MS-01).
/// [heroTag] is only set where the flag should fly to the Detail screen
/// (one tag per screen, so two tabs never share a tag).
class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country, this.heroTag});

  final Country country;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);
    final tag = heroTag;
    final flag = FlagImage(
      url: country.flagUrl,
      semanticLabel: 'Flag of ${country.name}',
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(country: country, heroTag: tag),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  tag == null ? flag : Hero(tag: tag, child: flag),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white70,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context
                            .read<FavoritesProvider>()
                            .toggle(country.code),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.black54,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '${country.capital ?? 'N/A'} · ${formatCompact(country.population)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
