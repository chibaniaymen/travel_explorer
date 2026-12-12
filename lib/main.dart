import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/budget_provider.dart';
import 'providers/countries_provider.dart';
import 'providers/detail_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/trips_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(
    // Providers live ABOVE MaterialApp: every screen (and every route pushed
    // later) can reach them. load() runs once, in create.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            lazy: false, create: (_) => CountriesProvider()..load()),
        ChangeNotifierProvider(
            lazy: false, create: (_) => FavoritesProvider()..load()),
        ChangeNotifierProvider(
            lazy: false, create: (_) => TripsProvider()..load()),
        ChangeNotifierProvider(
            lazy: false, create: (_) => ThemeProvider()..load()),
        ChangeNotifierProvider(
            lazy: false, create: (_) => BudgetProvider()..load()),
        ChangeNotifierProvider(
            lazy: false, create: (_) => QuizProvider()..loadBest()),
        ChangeNotifierProvider(create: (_) => DetailProvider()),
      ],
      child: const TravelExplorerApp(),
    ),
  );
}

class TravelExplorerApp extends StatelessWidget {
  const TravelExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeProvider>().mode;

    return MaterialApp(
      title: 'Travel Explorer',
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: const SplashScreen(),
    );
  }
}
