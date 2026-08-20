# WattSplit ⚡

A mobile-first Flutter app that lets a tenant in a shared compound work out a
**fair** split of the Ethiopian Electric Utility (EEU) bill — even though the
official SMS arrives weeks after the meter reader actually visited.

## The problem it solves

The EEU reader visits the compound between the **24th and 30th of the Ethiopian
month**, but the bill SMS lands weeks later. If a tenant only reads their
sub-meter when the SMS arrives, that reading includes extra days of usage from
the *next* cycle — so the split is unfair.

## The solution — a smart date-matching engine

1. **During the reading window (days 24–30)** the tenant logs quick daily
   snapshots of *both* meters (compound main meter + their own sub-meter).
2. **When the EEU SMS arrives**, the app parses it and finds the logged snapshot
   whose main-meter reading is **closest** to the official EEU reading — i.e. the
   day the reader most likely visited.
3. It then uses the **sub-meter value from that matched day** (minus the previous
   cycle's matched sub-meter) to compute the tenant's true usage and fair share.

```
matched     = argmin │ snapshot.mainMeter − eeuMeterReading │     (over all snapshots)
tenantUsage = matched.subMeter − previousMatched.subMeter
sharePct    = tenantUsage / eeuTotalConsumption × 100
yourShare   = eeuTotalAmount × sharePct / 100
remaining   = eeuTotalAmount − yourShare        (landlord / other tenants)
```

> Worked example (from the bundled sample SMS): main meter 96 912 kWh matches the
> snapshot logged at 96 905 (sub-meter 4 160). With a previous baseline of 4 000,
> tenant usage = 160 kWh = **25 %** of the 640 kWh cycle → **958.29 ETB** of the
> 3 833.15 ETB bill.

## Features

- **Daily snapshot logger** — date picker (Gregorian, with the Ethiopian
  equivalent + an "in-window" badge shown contextually), main- and sub-meter
  fields, persisted on device. Snapshots are shown in an accessible data table
  with per-day sub-meter deltas.
- **Smart EEU SMS parser** — paste the official message; a tolerant regex parser
  extracts the period, meter reading, consumption and amount. Falls back to
  manual entry, and every parsed field stays editable.
- **Calculation & matching engine** — closest-reading match, automatic baseline
  from the previous cycle (or a manual override), with guard rails and warnings
  (no snapshots, no baseline, negative usage, share > 100 %, large match gap).
- **Dashboard** — a prominent "Your share to pay" card with the percentage
  breakdown, a reading-window status nudge with a **live Ethiopian clock**, quick
  stats and recent cycles.
- **History** — every finalized bill with a full breakdown and month-over-month
  usage; tap a card for the detail sheet.
- **Full Amharic + Ethiopian localization** — the entire UI is translated to
  Amharic (አማርኛ), dates render in the Ethiopian calendar with Amharic month and
  weekday names, time uses the Ethiopian (habesha) clock, and an optional Ge'ez
  numeral mode (፩፪፫) is available. See the dedicated section below.
- **Google Sheets backup & multi-device sync** — every snapshot and bill is
  backed up to a Google Sheet you own, so installing the app on another family
  member's phone pulls the full history. Works offline (changes queue and flush
  when back online), reconciles with last-write-wins, and propagates deletes.
  See [Cloud backup](#cloud-backup--multi-device-sync) and
  [`sheets_backup/README.md`](sheets_backup/README.md).

## Project structure

```
lib/
  main.dart                     App entry; loads state, wires Provider + theme + l10n
  theme.dart                    Slate/zinc palette + emerald accent (Material 3)
  l10n/
    strings.dart                Hand-written English + Amharic string table (S)
  models/
    snapshot.dart               MeterSnapshot (date, mainMeter, subMeter) + JSON
    bill.dart                   Bill (EEU figures + match + computed split) + JSON
  services/
    eeu_parser.dart             Regex SMS parser  → EeuParseResult        (pure Dart)
    calculator.dart             Matching + share engine → CalcResult/Bill (pure Dart)
    sync_config.dart            Web App URL + shared secret (+ build-time defaults)
    sheets_sync_service.dart    HTTP transport + last-write-wins merge     (pure Dart)
  state/
    app_state.dart              ChangeNotifier; snapshots, bills, locale + Ge'ez + sync
  utils/
    ethiopian_date.dart         Gregorian ⇄ Ethiopian calendar (JDN-based) (pure Dart)
    ethiopian_time.dart         Gregorian → Ethiopian (habesha) clock       (pure Dart)
    geez_numerals.dart          Integer → Ge'ez numeral (፩፪፫)               (pure Dart)
    formatters.dart             Locale/calendar-aware ETB / kWh / date / time (intl)
  widgets/
    common.dart                 SectionCard, StatRow, Pill, WarningBanner, EmptyState
    share_card.dart             "Your share to pay" card + breakdown card
    reading_window.dart         Reading-window status card
    ethiopian_clock.dart        Live-ticking Ethiopian date + time
    ethiopian_date_picker.dart  Custom Ethiopian-calendar date picker
    settings_sheet.dart         Language + Ge'ez-numeral settings sheet
    snapshot_editor.dart        Add/edit snapshot bottom sheet
  screens/
    home_shell.dart             Bottom NavigationBar shell
    dashboard_screen.dart       Active cycle, reading window, quick stats, history
    snapshot_log_screen.dart    Snapshot data table + add/edit/delete
    bills_screen.dart           Bill history list + detail sheet
    bill_input_screen.dart      Paste/parse SMS, edit fields, live preview, save
test/
    ethiopian_date_test.dart    Calendar conversion + round-trips
    ethiopian_time_test.dart    Ethiopian clock conversion
    geez_numerals_test.dart     Ge'ez numeral conversion
    eeu_parser_test.dart        Both example SMS formats + tolerance + failure
    calculator_test.dart        Matching + share math + JSON round-trip
    app_state_test.dart         Persistence + auto-baseline integration
    sync_merge_test.dart        Last-write-wins reconciliation + tombstones
    widget_test.dart            App-boot smoke test (English + Amharic)
sheets_backup/
    Code.gs                     Apps Script Web App backend (paste into the sheet)
    README.md                   One-time Google-side setup walkthrough
```

**State management** is plain `ChangeNotifier` + `provider` (the Flutter
idiom that maps to the "React hooks" in the original brief). **Persistence**
uses `shared_preferences` — JSON arrays of snapshots and bills, plus the
language and Ge'ez-numeral preferences, on the device (the Flutter equivalent of
the brief's `localStorage` array).

## Localization — Amharic & Ethiopian calendar / time

The app **defaults to Amharic** (its users are Ethiopian tenants) and can be
switched to English from the translate button in the dashboard app bar; the
choice is persisted. `flutter_localizations` provides Amharic Material chrome
(dialogs, tooltips) too.

- **Language** — the whole UI is translated via a hand-written `S` string table
  (`lib/l10n/strings.dart`), one line per string, so it compiles with no code
  generation step and is trivial to extend with more locales.
- **Ethiopian calendar** — all dates render in the Ethiopian calendar with
  Amharic month names (መስከረም…ጳጉሜን) and weekday names (ሰኞ…እሑድ); the Gregorian date
  is shown as a secondary line. Date entry uses a **custom Ethiopian-calendar
  date picker** (13 months, correct Pagume length in leap years).
- **Ethiopian (habesha) time** — a live clock on the dashboard shows the current
  time on the Ethiopian dial (dawn = 12:00) with the Amharic day-part
  (ጠዋት / ከሰዓት / ማታ / ለሊት).
- **Ge'ez numerals** — an optional toggle renders Ethiopian calendar and clock
  numbers in Ge'ez digits (፳፻፲፰). Money and kWh always stay in Western digits,
  since Ge'ez has no zero or decimal point.

Worked rendering of the same instant (21 Dec 2025, 07:30):

| Mode | Date | Clock | Amount |
| --- | --- | --- | --- |
| English | `21 Dec 2025` | `1:30 morning` | `3,833.15 ETB` |
| Amharic | `ታኅሣሥ 12, 2018` | `1:30 ጠዋት` | `3,833.15 ብር` |
| Amharic + Ge'ez | `ታኅሣሥ ፲፪, ፳፻፲፰` | `፩:30 ጠዋት` | `3,833.15 ብር` |

## Cloud backup & multi-device sync

Every snapshot and bill is backed up to a Google Sheet **you own**, so the app
can be installed on several family members' phones and share one history.

- **How it connects** — a small [Google Apps Script Web App](sheets_backup/Code.gs)
  is deployed from your sheet. The app talks to that URL authenticated with a
  shared secret you choose. There is **no Google sign-in and no key file inside
  the APK** — just a URL and a password entered once in *Settings ▸ Backup &
  Sync* (or baked into the build with `--dart-define`).
- **What syncs** — on launch the app flushes anything queued locally, then pulls
  the whole sheet and merges. After every add/edit/delete the change is pushed in
  the background.
- **Offline-safe** — unsent changes sit in a persisted outbox and flush on the
  next successful sync, so nothing is lost without a connection.
- **Conflict handling** — reconciliation is **last-write-wins** on each record's
  `updatedAt`. Deletes are stored as tombstones (`deleted = TRUE`) so a deletion
  on one phone also removes the record on the others.

The one-time Google-side setup (add the script, deploy, connect the app) is in
**[`sheets_backup/README.md`](sheets_backup/README.md)**.

## Running locally

> **Heads-up for this machine:** the `flutter` on `PATH` (`/usr/lib/flutter`)
> is broken with `Wrong full snapshot version` (the Arch package's tool snapshot
> is out of sync with its Dart). A **working** Flutter 3.44.3 lives at
> `/opt/flutter/bin/flutter` — use that (or fix your `PATH`). The app was built,
> analyzed (0 issues) and tested (36 passing) with it. Substitute
> `/opt/flutter/bin/flutter` for `flutter` below if your `PATH` still points at
> the broken one.

```bash
# 1. From the project root, generate the platform runners (android/ios/web/…).
#    This adds the platform folders without touching lib/ or pubspec.yaml.
flutter create .

# 2. Fetch dependencies.
flutter pub get

# 3. Run on a connected device, emulator, or Chrome.
flutter run                 # pick a device when prompted
flutter run -d chrome       # or run it as a web app
flutter devices             # list what's available
```

### Build release artifacts

```bash
flutter build apk           # Android
flutter build ios           # iOS (on macOS)
flutter build web           # PWA
```

### Run the tests

```bash
flutter test                # runs the full suite in test/
flutter analyze             # static analysis (lints in analysis_options.yaml)
```

## Supported EEU SMS format

The parser handles the standard message and is tolerant of spacing, casing and
thousands separators:

```
Your electricity bill for DEC-2025(TAHISAS 2018) with the Meter
Reading(KWH)-96912.000and Consumption-640.000KWH has been generated
with amount of 3833.15 Birr
```

It extracts: Gregorian period (`DEC-2025`), Ethiopian period (`TAHISAS 2018`),
meter reading (`96912`), consumption (`640`), amount (`3833.15`). Anything it
can't read is flagged and can be typed in manually.

## How the baseline works across cycles

- The **first** bill you process has no prior cycle, so enter last reader visit's
  sub-meter reading in the *Previous baseline* field.
- Every bill after that **auto-uses the matched sub-meter of the most recent
  finalized bill** as its baseline — just leave the field blank. You can always
  override it.
