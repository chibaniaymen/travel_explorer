import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import 'explore_screen.dart';
import 'insights_screen.dart';
import 'my_trips_screen.dart';
import 'quiz_screen.dart';

/// The 4 tabs. IndexedStack keeps every tab alive, so the search text, the
/// scroll position and a quiz in progress survive a tab change.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().count;
    final now = DateTime.now();
    final activeTrips = context
        .watch<TripsProvider>()
        .trips
        .where((t) => t.phaseAt(now) != TripPhase.past)
        .length;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          ExploreScreen(),
          MyTripsScreen(),
          QuizScreen(),
          InsightsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.public),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${favorites + activeTrips}'),
              isLabelVisible: favorites + activeTrips > 0,
              child: const Icon(Icons.luggage_outlined),
            ),
            label: 'My trips',
          ),
          const NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            label: 'Quiz',
          ),
          const NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
