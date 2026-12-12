# AI Log

> Rule of the course: I must be able to explain and modify every file.
> Fill in the last field of each entry **after** you run and read the code.
> An entry saying "everything was perfect" is a red flag.

## Entry 1: first draft of the whole project

**1. What I asked**
Gave the AI the project brief and the slides of sessions 4, 5 and 6, and asked
it to generate the complete Travel Explorer project (models, services,
providers, screens, widgets, persistence, README).

**2. What the AI produced**
A full first draft: Country/Weather/Trip models, REST Countries v5 service with
pagination, Open-Meteo and Frankfurter services, 4 providers, 4 screens,
widgets, tests, README.

**3. What was wrong, missing or not adapted, and what I changed**
TODO: write this yourself after testing. Things worth checking first:
- [ ] The real REST Countries v5 JSON (open the URL in the browser with
      `&apikey=...`): is `region` a String or an object? `capitals` and
      `currencies` are lists of objects? Does `Country.fromJson` match?
- [ ] The brief writes the Open-Meteo host as `api.openmeteo.com`, the slides
      use `api.open-meteo.com` (the one used in the code). Confirm in the browser.
- [ ] Session 5 slides still show v3.1 field names (`name.common`, `flags.png`):
      outdated, v5 names are used instead.
- [ ] Run `flutter analyze` and `flutter test`: note every warning or failure.
- [ ] Test the error states: airplane mode, wrong key (401), a country whose
      currency Frankfurter does not support (Tunisia / TND).
- [ ] Anything you simplified or rewrote because you did not understand it.

## Entry 2: review, clean-up, image fix and new features

**1. What I asked**
Gave the AI the whole project as a .zip: review it and fix the issues, remove
the useless files, fix the image problem, and make the project harder, more
creative and more functional.

**2. What the AI produced**
- Review: the screenshots were never committed to git (untracked PNGs), the
  README pointed to `screenshots/budget.png` which does not exist, every file
  showed as modified because of mixed CRLF / LF line endings.
- Clean-up: removed `.idea/`, `*.iml`, `.flutter-plugins-dependencies`,
  `pubspec.lock`, the generated plugin registrants and the unused
  linux / macos / windows folders. `env.json` (the API key) is NOT in the
  delivered zip. Added `.gitattributes` (LF + binary PNGs) and a stricter
  `.gitignore`.
- New: offline cache of the countries (24 h, saves the 1,000 requests / month
  quota), Wikipedia summary, 5-day forecast, budget with a fallback rate API
  for TND / EGP..., sort by area, favorites-only filter, "Surprise me",
  loading skeleton, trip countdown + packing checklist, travel quiz (flags /
  capitals, easy / hard, best scores), Insights screen, bottom navigation.
- Tests: models, cache + provider logic, services with a fake HTTP function,
  quiz logic.

**3. What was wrong, missing or not adapted, and what I changed**
TODO: write this yourself after running the app. The AI could NOT run
`flutter analyze`, `flutter test` or the app when it wrote this code. Check:
- [ ] `flutter pub get`, `flutter analyze`, `flutter test`: note every error.
- [ ] Is the Wikipedia text right for tricky names (Georgia, Congo, Ireland)?
- [ ] Does the offline banner appear in airplane mode after one good load?
- [ ] Does the quiz work with a country that has no capital?
- [ ] Which new file could you NOT explain? Read it before you submit it.

## Entry 3: logo, app icon and splash screen

**1. What I asked**
Asked the AI for an image prompt (Nano Banana / Gemini) for a 3D logo, generated the logo and an icon-only version, then asked it to put them in the project.

**2. What the AI produced**
`assets/logo.png` and `assets/icon.png`, a splash screen (`lib/screens/splash_screen.dart`), the icon in the Explore app bar, launcher icons for Android / iOS / web, the app name "Travel Explorer", the `flutter_launcher_icons` config, and the README banner.

**3. What was wrong, missing or not adapted, and what I changed**
TODO: write this yourself after running the app (does the icon show on the launcher? does the splash blend with the background? how long does it last?).

## Entry 4
TODO: add one entry per significant AI use (prompt, output, what you fixed).
