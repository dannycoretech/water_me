# Water Me - Plant Care Reminder App

A Flutter capstone project that helps people with a handful of houseplants remember **which plant needs water today**. Each plant has its own watering interval, and the app shows a color-coded countdown so urgency is visible at a glance — green (fine), yellow (due today), red (overdue).

## Purpose

Generic to-do apps don't understand that a cactus and a fern have different schedules. Water Me focuses on one question: _what needs to be watered today?_ Target users are plant owners with roughly 3–15 houseplants in their home.

## Supported test environment

- Flutter SDK: `^3.11.0`
- Dart: `3.148.0`
- Tested on:
  - `Chrome`
  - `Android emulator`
- No external services, accounts, or network access required.

## How to run

1. Make sure Flutter is installed and `flutter doctor` reports no blocking issues.
2. From the project root:

```bash
flutter pub get
flutter run
```

3. To target a specific device

```bash
flutter devices
flutter run -d <device-id>
```

## Key features

- Plant list — every plant with its species, a color-coded due indicator, and a one-tap water button.
- Add / edit form — name (required), species, watering interval in days (required, must be a number > 0), last-watered date picker, note. Inline validation errors and a confirmation SnackBar on save.
- Detail screen — full plant information, a "Water now" button, edit and delete actions (delete asks for confirmation).
- Schedule screen — the same plants grouped into Overdue / Due today / Next 7 days / Later, each in a collapsible card that mirrors the list style.
- Local persistence — all plants are saved to SharedPreferences as a single JSON string and reloaded on launch, so data survives a full app restart. (This is the independently learned feature.)

## Data model

```dart
class Plant {
  final String id;
  final String name;
  final String species;
  final String note;
  final int intervalDays;
  final DateTime lastWatered;

  int get daysUntilNextWater =>
      intervalDays - DateTime.now().difference(lastWatered).inDays;
}
```

`daysUntilNextWater` drives all urgency coloring and schedule grouping.

## Project structure

```text
lib/
  main.dart
  models/
    plant.dart
  services/
    plant_storage.dart      # SharedPreferences read/write
  screens/
    home_screen.dart        # list + schedule via BottomNavigationBar
    add_edit_screen.dart    # shared create/edit form
    detail_screen.dart
    settings_screen.dart
  theme/
    app_theme.dart          # colors, AppBar, card decoration
  widgets/
      plant_card.dart       # reusable list item
```

## Future updates

- Notification: A live "app" that lives in phone nofitication when there are plants to water, when all plants are watered, the notification will be gone
- Multi device: Data currently lives only on the device, without any mode of transfer or sync data. Either use authentication and create/sign in account to sync data across devices, or transfer data by export, import data into json string.
- Plant picture: Currently there is just an icon for plants. In the future, user can take the plant picture and shown it there for easier identification (would need account and database for `multi device` goal)

## Acknowledgments

- Flutter documentation: https://docs.flutter.dev
- shared_preferences package: https://pub.dev/packages/shared_preferences
- showDatePicker: https://api.flutter.dev/flutter/material/showDatePicker.html
- form validation: https://docs.flutter.dev/cookbook/forms/validation
