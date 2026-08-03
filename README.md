# Habbit

Rabbit-themed habit tracker for iOS and Android. Complete habits to earn carrots, then feed your companion. Built with Flutter + optional Firebase cloud sync on the free tier.

## Features (MVP)

- Create, edit, and archive habits (daily or selected weekdays)
- Today checklist with completion toggles
- Streaks on the Habits tab
- Carrot rewards (+1 per habit completion per day)
- Rabbit companion with hunger/happiness and feed action (3 carrots)
- Anonymous Firebase Auth + Firestore sync when configured
- Local-only mode when Firebase is not configured

## Run locally

```bash
flutter pub get
flutter run
```

Without Firebase configured, the app stores data on-device via `shared_preferences` so you can develop and demo immediately.

## Cheap Firebase setup (recommended)

Stay on the **Spark (free)** plan. Enable only what MVP needs:

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add an **Android** app (`com.habbit.habbit`) and an **iOS** app (`com.habbit.habbit`)
3. Enable **Authentication → Anonymous**
4. Create a **Firestore** database (start in production mode)
5. Deploy rules from [`firestore/firestore.rules`](firestore/firestore.rules)
6. Install and run FlutterFire:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

7. Open [`lib/data/firebase/firebase_options.dart`](lib/data/firebase/firebase_options.dart) and set:

```dart
static const bool isConfigured = true;
```

(or let `flutterfire configure` regenerate the file, then keep `isConfigured = true`)

### Cost notes

- Anonymous Auth + Firestore only — no Cloud Functions, Storage, or Analytics required
- One profile doc, one habit doc per habit, one day doc per calendar day
- Offline persistence is built into Firestore, so sync stays cheap and resilient
- For personal / small usage this commonly stays within the free quota

## Project layout

```
lib/
  core/           theme, routing, reward math, shared widgets
  data/           models, local + Firestore repositories, providers
  features/       today, habits, rabbit, onboarding, settings
firestore/        security rules
```

## Tests

```bash
flutter test
```

## Reward rules

| Action | Effect |
| --- | --- |
| Complete habit today | +1 carrot (once per habit per day) |
| Uncomplete habit today | −1 carrot |
| Feed rabbit | −3 carrots, less hunger, more happiness |

Hunger slowly rises and happiness slowly falls over time until the next feed.
