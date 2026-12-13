<p align="center">
  <img src="screenshots/logo.png" alt="Ch the Travel Explorer" width="480">
</p>

<h1 align="center">Ch the Travel Explorer</h1>

<p align="center">
  A Flutter app to explore countries, check live weather, convert a travel
  budget, plan trips and test your geography.
</p>

<p align="center">
  Chibani Aymen, 3GLSI &middot; Polytech INTL 2026/2027 &middot; Atelier Flutter
</p>

## Screenshots

| Explore | Country detail | Weather + trip budget |
|---|---|---|
| <img src="screenshots/explore.png" width="260"> | <img src="screenshots/detail.png" width="260"> | <img src="screenshots/budget.png" width="260"> |

| Travel quiz | Insights | Plan a trip |
|---|---|---|
| <img src="screenshots/quiz.png" width="260"> | <img src="screenshots/insights.png" width="260"> | <img src="screenshots/trip_form.png" width="260"> |
### Search, filters and sorting

| Search + region filter | Sort by population | Favorites only |
|---|---|---|
| <img src="screenshots/filters.png" width="260"> | <img src="screenshots/population.png" width="260"> | <img src="screenshots/favorites.png" width="260"> |

### Trips, quiz and light mode

| My trips (countdown + checklist) | Quiz setup | Quiz result | Light mode |
|---|---|---|---|
| <img src="screenshots/trips.png" width="200"> | <img src="screenshots/quiz_setup.png" width="200"> | <img src="screenshots/quiz_result.png" width="200"> | <img src="screenshots/light.png" width="200"> |
## APIs used

| API | Used for | Key |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | Countries list (name, flag, capital, region, population, currency, coordinates, area) | **Yes** |
| [Open-Meteo](https://open-meteo.com) | Current weather + 5-day forecast from the country's latitude/longitude (chained from REST Countries) | No |
| [Frankfurter](https://frankfurter.dev) | Exchange rates for the trip budget (personal twist) | No |
| [open.er-api.com](https://www.exchangerate-api.com/docs/free) | Fallback rates for currencies Frankfurter does not have (TND, EGP, MAD...) | No |
| [Wikipedia REST](https://en.wikipedia.org/api/rest_v1/) | Short "About" text on the Detail screen | No |
| [flagcdn.com](https://flagcdn.com) | Flag image used only if the API gives no flag URL | No |

## How to run

1. Get a free API key on <https://restcountries.com>.
2. Create `env.json` at the root of the project (it is git-ignored, never commit it):
   ```json
   { "RC_API_KEY": "rc_live_ee8b5c4b0c274a4ba117fc0d87564316" }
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
  (offsets 0, 100, 200). The list is then **saved on the phone for 24 hours**,
  so reopening the app costs 0 requests. Pull to refresh forces a new download.
- Tests: `flutter test`
- Only Android, iOS and web are included. For a desktop target run
  `flutter create --platforms=windows,macos,linux .`

## Project structure

```
lib/
  main.dart                 MultiProvider above MaterialApp
  models/                   country, weather (+forecast), wiki_summary, trip (+checklist), quiz_question
  services/                 all HTTP code (country, weather, currency, wiki) + country_cache + ApiException
  providers/                countries, favorites, trips, theme, detail, budget, quiz
  screens/                  home_shell (4 tabs), explore, detail, my_trips, trip_form, quiz, insights
  widgets/                  country_card, filter_bar, weather_card, about_card, budget_card, ...
  utils/                    format helpers, stats (regions, top lists)
test/                       models, services (fake HTTP), cache/provider logic, quiz logic
```

## Features

**Explore**
- Grid of countries (flag, name, capital, population), search as you type,
  filter by region, sort by name / population / area, "favorites only" chip.
- "Surprise me" opens a random country among the ones shown.
- Pull to refresh. Loading skeleton while the list loads.
- Offline: the saved list is shown with a banner instead of an error screen.
  A failed refresh keeps the current list and shows a message.

**Detail**
- Facts (capital, region, population, area, density, currency), Wikipedia
  text, current weather + 5-day forecast, favorite toggle, "Plan a trip".
- Trip budget: see "Personal twist" below.

**My trips**
- Favorites and planned trips: countdown ("In 12 days", "Day 3 of 7"),
  packing checklist with progress, notes, edit and delete.
- "Plan a trip" can pick any country from a searchable list.

**Travel quiz**: guess the country from its flag or its capital, 10 questions,
easy (random wrong answers) or hard (wrong answers from the same region),
streak counter and a best score saved per mode.

**Insights**: world numbers (population by region, most populated, largest,
most crowded) and your own travel stats.

**Errors**: every API call has 3 states (loading / error / done). Errors have a
Retry button, except invalid key (401) and quota reached (429), because
retrying cannot fix them.

**Bonus**: dark / light mode (remembered), Hero animation on flags, unit tests.

## Personal twist: Trip budget

On the Detail screen of any country, enter a **daily budget** in your home
currency and a **number of days**. The app converts it into the destination's
currency and shows the daily amount and the trip total.

- The home currency, the daily budget and the number of days are saved
  (`shared_preferences`).
- Rates come from **Frankfurter** (European Central Bank).
- Frankfurter supports only about 30 currencies (TND, EGP, MAD... are not
  included). The supported list is checked **before** asking for a rate, so
  no request is wasted on a 404. For an unsupported currency a **fallback API**
  (open.er-api.com) is used, and the screen says which source gave the rate.
  If no rate exists at all, a clear message is shown instead of a crash.
- Code: `services/currency_service.dart`, `providers/budget_provider.dart`,
  `widgets/budget_card.dart`.

The quiz and the Insights screen are extra features added on top of the twist.

## Logo and app icon

- `assets/logo.png`: full logo with the title, shown by the splash screen (`lib/screens/splash_screen.dart`).
- `assets/icon.png`: app icon (Explore app bar + launcher icon).
- The launcher icons are already generated for Android, iOS and web. To regenerate them after changing `assets/icon.png`: `dart run flutter_launcher_icons`.

## State management

- `CountriesProvider`: the list, `Status`, search / region / sort / favorites
  filter, and the cache logic. The screens only `watch` to show and `read` to act.
- `FavoritesProvider`, `TripsProvider`, `BudgetProvider`, `QuizProvider`:
  saved with `shared_preferences` on every change.
- `DetailProvider`: weather and Wikipedia results per country, so going back
  and forth does not call the APIs again.
- Services receive their HTTP function in the constructor, so the tests use a
  fake one and never touch the internet.
