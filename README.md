# TrackTrain: Gamified Habit Tracker

**TrackTrain** is a standalone, backend-free Flutter habit-tracking app that gamifies streak maintenance using custom-animated train visualizations. Every habit represents a "Train Line," and maintaining daily streaks attaches cargo cars and upgrades locomotives in your Depot.

---

## Downloads

You can download the pre-compiled builds for different platforms directly from the [GitHub Releases](https://github.com/Manvikamboz/TrackTRain/releases) page:

- **Android**: [Download Android APK](https://github.com/Manvikamboz/TrackTRain/releases/latest/download/app-release.apk)
- **Linux**: [Download Linux Desktop Build](https://github.com/Manvikamboz/TrackTRain/releases/latest/download/tracktrain-linux.tar.gz)
- **iOS**: Due to Apple's sandboxing rules, direct side-loading requires alt-app stores (like AltStore or Sideloadly) using the developer-signed `.ipa` package, or deploying via TestFlight. Alternatively, you can run the source code on an iOS simulator or provisioned physical device:
  ```bash
  /home/manvi/development/flutter/bin/flutter run -d ios
  ```

---

## Key Features
- **Train Custom Painter**: Custom 2D Canvas API rendering of **Steam**, **Diesel**, **Bullet**, **Maglev**, and **Cyberpunk** engines.
- **Local Persistence**: Full data persistence (Habits, Streak statistics, EXP, Gold, and unlocked visual Themes) via `shared_preferences`.
- **Depot Museum & Theme Store**: Earn Gold by completing daily routes to buy stunning backdrops like **Synthwave City**, **Starry Desert**, and **Cosmic Nebula**.
- **Time Travel logs**: Tap any date in the 30-day retroactive calendar to retroactively board past departures.
- **Level Up Dialogs**: Level up from a *Steam Conductor* to a *Cyber Rail Chief* to unlock futuristic train models.

---

## How to Run the Codebase

Ensure you run these commands from the root directory of the project: `/home/manvi/Desktop/TrackTrain`.

### 1. View Available Devices
Check which targets (Chrome/Web, Linux Desktop, or Android/iOS simulators) are connected:
```bash
/home/manvi/development/flutter/bin/flutter devices
```

### 2. Run the App
Launch the app in debug mode on a specific device:

#### **Run on Web (Chrome)**
Recommended for quick, hardware-accelerated rendering testing using CanvasKit:
```bash
/home/manvi/development/flutter/bin/flutter run -d chrome
```

#### **Run on Linux Desktop**
Run the native desktop version of the application:
```bash
/home/manvi/development/flutter/bin/flutter run -d linux
```

#### **Run on All Connected Devices**
```bash
/home/manvi/development/flutter/bin/flutter run -d all
```

---

## Testing & Code Quality

### Run Unit and Widget Tests
Verify the state transitions, streak calculations, and UI widget loadings:
```bash
/home/manvi/development/flutter/bin/flutter test
```

### Run Static Analysis (Linter)
Check for styling guidelines, formatting, or compiler warnings:
```bash
/home/manvi/development/flutter/bin/flutter analyze
```

---

## Project Structure
```text
lib/
├── main.dart                  # App bootstrap and ThemeData settings
├── models/
│   └── habit.dart             # Habit structure, streak math, and serialization
├── services/
│   └── storage_service.dart   # SharedPreferences JSON persistence layer
├── screens/
│   ├── home_screen.dart       # Main depot dashboard and level manager
│   ├── add_habit_screen.dart  # Form to commission new lines
│   ├── habit_detail_screen.dart # Interactive calendar log & stats view
│   └── museum_screen.dart     # Theme shop and Achievements board
└── widgets/
    ├── habit_card.dart        # Custom checkin buttons & list item
    ├── train_painter.dart     # Custom engine & car drawing loop
    ├── theme_background.dart  # Dynamic vector backdrops
    └── confetti_particle.dart # Physics-driven success explosions
```
