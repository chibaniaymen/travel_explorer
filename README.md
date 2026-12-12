# Travel Explorer

A Flutter app to explore countries, check live weather and convert a travel
budget, and plan your own trips.
Chibeni Aymen, 3GLSI
Polytech INTL 2026/2027
Atelier Flutter.

## Screenshots

| Explore | Sort by population | Search + region filter |
|---|---|---|
| ![Explore](screenshots/explore.png) | ![Population](screenshots/population.png) | ![Filters](screenshots/filters.png) |

| Detail | Favorites | Planned trips |
|---|---|---|
| ![Detail](screenshots/detail.png) | ![Favorites](screenshots/favorites.png) | ![Trips](screenshots/trips.png) |

| Light mode | Trip budget (personal twist) |
|---|---|
| ![Light mode](screenshots/light.png) | ![Budget](screenshots/budget.png) |
## APIs used

| API | Used for | Key |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Countries list (name, flag, capital, region, population, currency, coordinates, area) | **Yes** |
| [Open-Meteo](https://open-meteo.com) | Current weather from the country's latitude/longitude (chained from REST Countries) | No |
| [Frankfurter](https://frankfurter.dev) | Exchange rates for the trip budget (personal twist) | No |

## How to run

1. Get a free API key on <https://restcountries.com>.
2. Create `env.json` at the root of the project (it is git-ignored, never commit it):
   ```json
   { "RC_API_KEY": "your_key_here" }
   ```
   (`env.example.json` shows the format.)
3. Run:
   ```bash
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```
   or: `flutter run --dart-define=RC_API_KEY=your_key_here`

   In Android Studio: *Run > Edit Configurations > Additional run args* →
   `--dart-define-from-file=env.json`.

Notes:
- On Chrome, add `localhost` to your key's allowed origins on restcountries.com.
- Without a key, the app does not crash: it shows a clear message.
- The free plan allows 1,000 requests per month. A full load is 3 requests
  (offsets 0, 100, 200); the list is loaded once, in the provider.
- Tests: `flutter test`

## Project structure

```
lib/
  main.dart                 MultiProvider above MaterialApp
  models/                   country.dart, weather.dart, trip.dart (fromJson / toJson)
  services/                 all HTTP code (country, weather, currency) + ApiException
  providers/                countries (list + search/filter/sort), favorites, trips, theme
  screens/                  explore, detail, my_trips, trip_form
  widgets/                  country_card, filter_bar, weather_card, budget_card, error_view, flag_image
  utils/                    small formatting helpers
```

## Features

- Grid of countries (flag, name, capital), search as you type, filter by region,
  sort by name or population, pull to refresh.
- Detail screen: country info, live weather, favorite toggle, "Plan a trip".
- My Trips: favorites and planned trips (dates + notes), saved with
  `shared_preferences` so they survive a restart.
- Loading indicator everywhere, and error messages with a Retry button
  (no internet, timeout, server down, empty result). Invalid key (401) and
  quota reached (429) show a message **without** Retry, because retrying
  cannot fix them.
- Bonus: dark/light mode (remembered), Hero animation on flags, unit tests.

## Personal twist: Trip budget

On the Detail screen, enter a daily budget in your home currency and a number
of days: the app converts it into the destination's currency with Frankfurter
(daily amount and trip total).
Frankfurter supports only ~30 currencies (TND is not one of them): the supported
list is checked first, and a clear message is shown instead of a failing request.

## State management

- `CountriesProvider`: the list, `Status` (loading / error / done), search,
  region and sort. The screens only `watch` to show and `read` to act.
- `FavoritesProvider` and `TripsProvider`: saved on every change.
- A favorite toggled on Detail updates Explore and My Trips instantly because
  all three screens watch the same provider.
