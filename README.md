# Habbit

Rabbit-themed habit tracker for iOS and Android. Complete habits to earn carrots, then feed your companion. Built with Flutter + optional Firebase cloud sync on the free tier.

## Features

- Create, edit, and archive habits (daily or selected weekdays)
- Today checklist with completion toggles and streaks
- Carrot rewards (+1 per habit completion; perfect-day bonus)
- Rabbit companion with hunger/happiness, feed action, and growth stages
- **RPG layer**: Power / Speed / Charm / Luck, levels, XP
- **Carrot Store**: buy and equip fur, hats, accessories
- **Adventures**: spend carrots for loot + XP
- **Meadow Meet**: date NPC suitors and breed new rabbits
- **Arena PvP**: publish your rabbit and fight other players (NPC fallback)
- **Quests tab**: rotating daily / weekly / seasonal challenges
- **10k steps** daily goal with quick logging
- Streak shields, perfect-day + comeback bonuses
- Anonymous Firebase Auth + Firestore sync (local fallback otherwise)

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
4. Create a **Firestore** database (production mode is fine)
5. **Required:** publish security rules or the app will show “insufficient permissions”:
   - Console: Firestore → **Rules** → paste [`firestore/firestore.rules`](firestore/firestore.rules) → **Publish**
   - Or CLI: `firebase deploy --only firestore:rules`
6. Install and run FlutterFire **from the project root** (this writes `lib/firebase_options.dart`):

```bash
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
firebase login
flutterfire configure
```

Select your Firebase project and enable **web** (plus iOS/Android if you want).

7. Confirm [`lib/firebase_options.dart`](lib/firebase_options.dart) no longer contains `REPLACE_ME` in the `web` block, then fully restart:

```bash
flutter run -d chrome
```

Check **Settings → Cloud sync**. It should say ready and show your project id.

**Important:** edit/configure `lib/firebase_options.dart` (FlutterFire default). Older docs mentioned `lib/data/firebase/firebase_options.dart` — that path only re-exports the real file now.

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
| Perfect day (all habits) | +2 bonus carrots |
| Uncomplete habit today | −1 carrot |
| Feed rabbit | −3 carrots, less hunger, more happiness, +1 growth feed |
| Claim quest | Bonus carrots from the challenge card |
| Buy streak shield | −8 carrots, +1 shield |
| Comeback (2+ days away) | +3 carrots |

Hunger slowly rises and happiness slowly falls over time until the next feed.

Rabbit stages by total feeds: Hatchling (0) → Youngster (3) → Meadow Rabbit (10) → Legend Hopper (25).
