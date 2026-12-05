# Mizan

Personal expense manager built with Flutter. Offline first: every record stays on the
device in a local SQLite database.

Version 1.0.0. Platforms: Android and iOS.

## Features

- Record expenses and income with amount, category, date, and note.
- Categories with color and icon; per category monthly budget.
- Monthly overview: balance, spending by category (donut), daily spending bars, and
  month navigation.
- Budgets per category with progress bars and over budget warnings.
- Recurring transactions with daily, weekly, monthly, and yearly rules. Due entries are
  posted automatically at launch, including cycles missed while the app was closed.
- Savings goals with target amount, optional target date, and add or withdraw
  contributions.
- Search and filter in the Activity screen, editing and deleting any entry.
- CSV export to the device documents folder.
- A personal greeting on the overview and a one tap toggle that hides every
  balance on the screen.
- Adaptive layout: bottom navigation on phones, navigation rail from 900 px wide,
  editors in a bottom sheet on phones and in a dialog on wide screens.

## Tech stack

| Layer | Choice |
| --- | --- |
| Framework | Flutter 3.50.2, Dart 3.14.2 |
| UI components | material_ui 1.1 |
| State management | provider 6 (ChangeNotifier) |
| Storage | sqflite 2.4 on device, sqflite_common_ffi for tests |
| Charts | fl_chart 1.3 |
| Formatting | intl 0.20 |
| File paths | path, path_provider |
| Font | Inter (variable, bundled) |

## Project structure

```
lib/
  main.dart                  entry point
  app.dart                   MaterialApp and theme wiring
  core/
    theme.dart               palette, typography, shared styles
    format.dart              money and date formatting
    aggregates.dart          month totals, category sums, daily series
    recurrence.dart          next occurrence and due date math
    category_visuals.dart    icon and color helpers
  data/
    db.dart                  schema version 2, creation and upgrade
    models.dart              TransactionRecord, Category, Goal, RecurringRule
    repository.dart          all SQL access and applyDueRecurring
  state/
    app_state.dart           app wide state and actions
  ui/
    shell.dart               adaptive navigation shell
    page_body.dart           shared page layout
    widgets/                 cards, progress bar, month switcher, empty state
  features/
    overview/ activity/ budgets/ goals/ recurring/ categories/ editor/
    settings/ export/
test/
  recurrence_test.dart       date math and labels
  database_test.dart         real SQLite integration
  app_flow_test.dart         widget level flows
  aggregates_test.dart, csv_test.dart
```

## Data model

Schema version 2. Upgrade from version 1 only adds tables, no data is rewritten.

| Table | Columns |
| --- | --- |
| categories | id, name, type (expense or income), icon, color, monthly_budget_cents, sort_order |
| transactions | id, amount_cents, type, category_id, note, occurred_on, created_at |
| recurring_rules | id, amount_cents, type, category_id, note, frequency, start_on, next_due_on, active, created_at |
| goals | id, name, target_cents, saved_cents, target_date, created_at |
| settings | key, value |

Conventions:

- Money is stored as integer cents, never floating point.
- Dates are stored as epoch milliseconds of local midnight, so "occurred on" is stable
  across time zones.
- Foreign keys are enabled on every connection. A category cannot be deleted while a
  transaction or recurring rule references it.
- An index on transactions(occurred_on) keeps month queries fast.

## Recurring rules

Each rule stores the first occurrence (start_on) and the next due date. When due dates
are generated:

- The day of the month is taken from start_on and clamped to the month length, so a rule
  anchored on the 31st fires on Feb 28 and returns to Mar 31 rather than drifting.
- All due and missed dates up to today are posted inside one SQL transaction, and
  next_due_on is advanced in the same transaction, so a second launch cannot duplicate
  entries.
- Paused rules keep their schedule but post nothing until resumed.

## Getting started

```
flutter pub get
flutter run
```

Requires Flutter 3.50 or newer. The Android build needs a JDK and Android SDK; the iOS
build needs Xcode on macOS.

## Tests

```
flutter analyze
flutter test
```

33 automated tests cover recurrence math, database behavior against real SQLite,
aggregations, CSV output, and widget level flows.

## Release build

```
flutter build apk --release
```

Release signing reads android/key.properties. The keystore and that properties file are
deliberately not part of this source package. Without them the build falls back to debug
signing, which is fine for running locally but not for store distribution.

## Scope and limitations

- The interface is English only; Arabic and right to left layout are not implemented.
- No bank SMS import and no cloud sync by design; the app has no network dependency.
- The iOS target exists in the project but was not built or verified, since that requires
  a Mac.
