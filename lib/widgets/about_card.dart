import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/status.dart';
import '../providers/detail_provider.dart';
import 'section_card.dart';

/// A few sentences about the country from Wikipedia.
/// If Wikipedia has nothing usable, the card is simply not shown.
class AboutCard extends StatefulWidget {
  const AboutCard({super.key, required this.country});

  final Country country;

  @override
  State<AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends State<AboutCard> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    context.read<DetailProvider>().loadAbout(widget.country);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DetailProvider>().aboutFor(widget.country.code);

    switch (state.status) {
      case Status.loading:
        return const SectionCard(
          title: 'About',
          icon: Icons.menu_book_outlined,
          child: LinearProgressIndicator(),
        );
      case Status.error:
        final canRetry = state.error?.canRetry ?? false;
        return SectionCard(
          title: 'About',
          icon: Icons.menu_book_outlined,
          child: Row(
            children: [
              const Expanded(child: Text('Description unavailable right now.')),
              if (canRetry)
                TextButton(
                  onPressed: () => context
                      .read<DetailProvider>()
                      .loadAbout(widget.country, force: true),
                  child: const Text('Retry'),
                ),
            ],
          ),
        );
      case Status.done:
        final summary = state.data;
        if (summary == null) return const SizedBox.shrink();

        return SectionCard(
          title: 'About',
          icon: Icons.menu_book_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (summary.description != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    summary.description!,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              Text(
                summary.extract,
                maxLines: _expanded ? null : 4,
                overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(_expanded ? 'Show less' : 'Read more'),
                  ),
                  const Spacer(),
                  Text('Source: Wikipedia',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ],
          ),
        );
    }
  }
}
