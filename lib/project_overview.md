# Daily Tracker — Project Overview

## What Is This App?

**Daily Tracker** is a personal productivity & health logging mobile app built with **Flutter/Dart**. It lets users track their daily food intake, gym workouts, and general notes — all stored locally on the device (no backend/server required).

---

## Tech Stack

| Layer | Technology | Details |
|---|---|---|
| **Language** | Dart | SDK `^3.11.1` |
| **Framework** | Flutter | Material Design 3, multi-platform |
| **Local Storage** | Hive (v2.2.3) + hive_flutter (v1.1.0) | Key-value NoSQL DB on device |
| **Persistence** | shared_preferences (v2.2.2) | Auth state & user credentials |
| **Image Handling** | image_picker (v1.0.7) | Gallery/camera access |
| **Icons** | cupertino_icons (v1.0.8) | iOS-style icon set |
| **App Icons** | flutter_launcher_icons (v0.13.1) | Custom icon generation |
| **Linting** | flutter_lints (v6.0.0) | Code quality |
| **Target Platforms** | Android, iOS, Web, Linux, macOS, Windows | Full multi-platform scaffold |

> [!NOTE]
> `login_screen.dart` imports `shared_preferences`, but this package is **NOT listed in pubspec.yaml**. This screen is also NOT integrated into the app's navigation flow.

---

## Project Structure

```
app/
├── lib/
│   ├── main.dart                  # App entry point (Auth check + Routing)
│   ├── project_overview.md        # This document
│   ├── screens/
│   │   ├── navigation_screen.dart # Bottom nav shell (Unified App Bar)
│   │   ├── foodscreen.dart        # Food calorie tracker
│   │   ├── gym_screen.dart        # Gym workout + health tracker
│   │   ├── notescreen.dart        # Daily notes tracker
│   │   ├── login_screen.dart      # Dynamic login (SharedPreferences)
│   │   └── signup_screen.dart     # User registration
│   └── widgets/
│       └── logo_app_bar.dart      # Shared AppBar with Global Logout
├── assets/
│   └── images/
│       ├── dart_logo.png          # App logo (used in AppBar)
│       └── icon.png               # App launcher icon
├── android/                       # Android native build config
├── ios/                           # iOS native build config
└── test/                          # Flutter test directory
```

---

## Screen-by-Screen Breakdown

### 1. `NavigationScreen` — Bottom Nav Shell
- Manages 4 tabs: **Home · Food · Gym · Notes**
- Uses `IndexedStack` to preserve screen state across tab switches.

### 2. `HomeScreen` (in `main.dart`) — Dashboard
- Dark gradient (red → black) with 3 large navigation buttons.
- Bridges the dashboard UI to the bottom nav controller.

### 3. `FoodScreen` — Calorie Logger
- Browse entries by day via date arrows.
- Live "🔥 Daily Calories" total calculation.
- Add/Edit (dialog)/Delete functionality.

### 4. `GymScreen` — Workout & Health Hub
- **Progress Photo:** Circular avatar, gallery picking, persistent storage.
- **Water Tracker:** Interactive 8-glass goal.
- **Weekly Chart:** Custom bar chart for last 7 days of activity.
- **Session Types:** Morning / Afternoon / Evening / Late Night logs.

### 5. `NotesScreen` — Daily Notes
- Browse entries by day.
- Visual cards with random fruit emoji icons 🍓🍎🍌.
- Add/Edit/Delete functionality.

---

## Current Situation & Features

| Status | Feature | Details |
|---|---|---|
| ✅ **Auth Flow** | Dynamic Login/Signup | Real credentials stored in SharedPreferences. |
| ✅ **Global Logout** | Integrated Logout | Accessible from any screen via `LogoAppBar`. |
| ✅ **Persistence** | Reliable Storage | Auth state persists across app restarts. |
| ✅ **Dependencies** | Fixes Applied | `hive` and `shared_preferences` properly configured. |

---

## Remaining Tech Debt

| # | Item | Impact |
|---|---|---|
| 1 | No central state management | Harder to scale beyond simple tracking. |
| 2 | No typed Hive adapters | Risk of data corruption if schemas change. |
| 3 | Gym Weekly Chart labels | Visual bug showing `-6` to `-1` instead of names. |
| 4 | No unit/widget tests | Low confidence for future refactoring. |
