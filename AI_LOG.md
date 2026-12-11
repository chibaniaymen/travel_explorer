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

## Entry 2
TODO: add one entry per significant AI use (prompt, output, what you fixed).
