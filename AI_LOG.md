# AI Log

> Rule of the course: I must be able to explain and modify every file.
> An entry saying "everything was perfect" is a red flag, so each entry below
> lists what was wrong or missing, including mistakes of the AI and my own.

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
- **Repository problems the AI did not notice.** When I reviewed the project
  (with the AI, see Entry 2), the screenshots in `screenshots/` had never been
  committed to git, so the images did not appear on GitHub. The README also
  pointed to `screenshots/budget.png`, which did not exist.
- **Files that should not be in git:** `.idea/`, `*.iml`,
  `.flutter-plugins-dependencies`, `pubspec.lock`, generated plugin registrants,
  and the unused `linux/`, `macos/` and `windows/` folders. Almost every file
  also showed as modified because of mixed CRLF / LF line endings.
- **Frankfurter and TND.** As the brief warns, Frankfurter does not support
  some currencies. In the first version the app showed "EGP is not supported
  by Frankfurter, so no conversion is available" for Palestine. It did not
  crash, but my personal twist (the trip budget) was useless for those
  countries. I changed this in Entry 2.
- **Real data check.** The real REST Countries v5 response is read correctly
  by `Country.fromJson`: the app shows all 250 countries. The weather also
  loads with the host used in the code (`api.open-meteo.com`), although the
  brief writes `api.openmeteo.com`, so I kept the one that works.
- **Not done in this entry:** I did not test airplane mode or a wrong key (401)
  on the first version.

## Entry 2: review, clean-up, image fix and new features

**1. What I asked**
Gave the AI the whole project as a .zip: review it and fix the issues, remove
the useless files, fix the image problem, and make the project harder, more
creative and more functional.

**2. What the AI produced**
- Review: the untracked screenshots, the broken `budget.png` reference, the
  mixed line endings.
- Clean-up: removed `.idea/`, `*.iml`, generated files, `pubspec.lock` and the
  unused desktop folders. Added `.gitattributes` (LF, PNG as binary) and a
  stricter `.gitignore`.
- New: offline cache of the countries (24 h, to protect the 1,000 requests /
  month quota), Wikipedia summary, 5-day forecast, a fallback rate API for
  currencies Frankfurter does not have, sort by area, favorites-only filter,
  "Surprise me", loading skeleton, trip countdown and packing checklist,
  travel quiz, Insights screen, bottom navigation.
- Tests: models, cache and provider logic, services with a fake HTTP function,
  quiz logic.

**3. What was wrong, missing or not adapted, and what I changed**
- **The AI could not run Flutter.** Its sandbox was reset in the middle of the
  task, so the screens, widgets and tests were only checked with a syntax
  parser. It said so, and I ran the real tools myself:
  `flutter pub get` worked, `flutter test` passed (59 tests), and
  `flutter analyze` reported 2 info hints and no errors.
- **The 2 analyze hints, fixed by me:**
  `dangling_library_doc_comments` in `lib/models/weather.dart` (the first
  comment lines used `///`, I changed them to `//`) and
  `prefer_function_declarations_over_variables` in
  `test/wiki_service_test.dart` (I added an `// ignore:` line for that
  closure).
- **A deprecation I left alone.** In the AI's own check, `package:flutter/material.dart`
  was marked as deprecated (info level). My own `flutter analyze` did not show
  it, so I did not migrate to another package.
- **A wrong Flutter API, caught before delivery.** The AI first used
  `Badge.count(...)` for the tab badge and replaced it with the plain
  `Badge(label: ...)` constructor.
- **My mistake: wrong folder.** The zip unpacks into a nested
  `travel_explorer` folder. I ran `flutter pub get` one level too high
  ("Expected to find project root") and had to `cd` into the folder that
  contains `pubspec.yaml`.
- **My mistake: missing API key.** The first run in Chrome showed "API key
  missing". `env.json` is git-ignored and was not in the new folder, and the
  run argument `--dart-define-from-file=env.json` was missing. I copied
  `env.json` back and added the argument.
- **The old screenshots were misleading.** They showed the first version
  (no bottom navigation, no quiz, and the "EGP is not supported" message).
  I retook them from the new version.
- **Not tested yet:** the offline banner in airplane mode, the quiz with a
  country that has no capital, and the Wikipedia text for tricky names
  (Georgia, Congo, Ireland). Mauritania and Palestine work.

## Entry 3: logo, app icon and splash screen

**1. What I asked**
Asked the AI for an image prompt (Nano Banana / Gemini) for a 3D logo with the
title "Ch the Travel Explorer", generated the logo and an icon-only version
with it, then asked the AI to put them in the project.

**2. What the AI produced**
`assets/logo.png` and `assets/icon.png`, a splash screen
(`lib/screens/splash_screen.dart`), the icon in the Explore app bar, launcher
icons for Android, iOS and web, the app name "Travel Explorer", the
`flutter_launcher_icons` config, and a README banner.

**3. What was wrong, missing or not adapted, and what I changed**
- **The first logo was too detailed for an icon.** Hundreds of tiny flags turn
  into noise at 48 px, and it contained text, which launcher icons should not
  have. I asked for a second, simplified version with about 15 big flags and no
  text.
- **The logo was too small on GitHub.** The image has large empty margins, so
  it looked tiny in the README. The AI cropped it and I set a larger width.
- **The AI generated the launcher icons with a script**, not with
  `flutter_launcher_icons`, because it could not run Flutter. The config is in
  `pubspec.yaml` so the command can regenerate them. I checked the icon in the
  app bar and in the Chrome tab; I have not checked the Android launcher icon
  yet.

## Entry 4: Git, GitHub and the README

**1. What I asked**
Asked the AI how to push the project to my existing GitHub repository, fix the
README, and follow the course's Git workflow.

**2. What the AI produced**
Step-by-step PowerShell commands, a new README (title, logo, screenshots, APIs,
how to run), a "Personal twist" section, and a branch workflow with small
commits.

**3. What was wrong, missing or not adapted, and what I changed**
- **I ran placeholders literally.** The commands contained `YOUR_USERNAME`,
  `Your Name` and `PASTE_THE_REAL_URL`. The first clone failed, and my Git
  identity was set to a fake name until I corrected it with my real name and
  email.
- **Wrong copy path, repo looked empty.** A copy step used a folder that did not
  exist, so the files were not copied and an empty state was pushed. GitHub
  showed an empty repository. I restored everything from the earlier commit
  with `git checkout <commit> -- .`.
- **The README on GitHub was still the old one**, with broken image links,
  because the new `README.md` had not replaced the old file in the repo folder.
  I replaced the file and pushed again.
- **The README missed one thing from the brief.** Checking it against the
  brief, the personal twist (Trip budget) was only a single bullet. The AI
  added a dedicated "Personal twist" section.
- **Push rejected.** I had edited the README on GitHub's website, so my local
  `main` was behind. I fixed it with `git pull origin main --no-rebase` and
  pushed. Git opened Vim for the merge message and I saved it with `:wq`.
- **An Android Studio terminal error** (a "read lock" exception in the IDE's
  command completion) looked scary, but it is an IDE bug, not a problem in my
  project or in Git.
- **Commit history.** My history has a few big commits (for example the
  rebuild). I did not rewrite it. From now on I use a branch per change, with
  small commits and messages like `docs:`, `feat:` and `fix:`. The two `docs/`
  branches were merged into `main` and then deleted.
