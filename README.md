# Current Choghadiya (`choghadiya_app`)

A clean, offline-first **Flutter** application for viewing live **Choghadiya** timings, **Panchang** details, **Tithi Calendar**, and upcoming **Indian/Gujarati Festivals** — with full support for **Gujarati (ગુજરાતી)**, **Hindi (हिंदी)**, and **English**.

Built with Material 3 and calculated directly on-device using astronomical formulas (no backend or internet connection required).

---

## ✨ Features

### 1. Live Choghadiya (આજનું ચોઘડિયું)
- **Real-time Active Slot Banner** with live countdown timer (`HH:MM:SS`) and animated progress bar.
- **Next Good Slot Hint** displayed automatically when the current slot is inauspicious.
- **Day & Night Choghadiya** toggle (8 day slots from sunrise to sunset, 8 night slots from sunset to next sunrise).
- **Color-coded Quality Indicators** — Auspicious (Green), Neutral / Travel (Amber), and Inauspicious (Red).
- **Vedic Midnight Support** — automatically respects the previous Vedic day when viewed before sunrise.
- **Date Picker** — inspect Choghadiya timings for any date from `2020` to `2100`, with a quick button to jump back to live today.

### 2. Daily Panchang & Muhurat
- **Sunrise & Sunset** times computed for the day.
- **Abhijit Muhurat** (8th of 15 daytime muhurtas, centered at solar noon) and **Rahu Kaal** (1/8th of daytime based on weekday), highlighted live when active.
- **Tithi, Paksha, Gujarati Month & Vikram Samvat** displayed for the selected date.
- **Moon Rashi (રાશિ)** and **Nakshatra (નક્ષત્ર)** indicators.
- **Automatic Alerts** for **Panchak (પંચક)** and **Vinchhudo (વિંછુડો)**.

### 3. Tithi Calendar (તિથિ કેલેન્ડર)
- Monthly interactive calendar showing the Tithi (`Sud`/`Vad` day, `Poonam`, `Amas`) in every cell.
- Visual highlights and legend for **Festivals**, **Ekadashi**, **Poonam**, and **Amas**.
- Tap any date to view its full Panchang details, moon phase emoji, sunrise/sunset, Rashi, Nakshatra, Panchak/Vinchhudo flags, and festival name.
- Quick navigation to previous/next month and jump to **Today**.

### 4. Upcoming Festivals (તહેવારો)
- Lists upcoming festivals over the next **365 days**, including Gujarati/Hindu tithi-based festivals (Diwali, Holi, Navratri, Janmashtami, Ganesh Chaturthi, Maha Shivratri, Ekadashi, etc.) and fixed-date observances (Uttarayan, Republic Day, Independence Day, Gandhi Jayanti, Christmas).
- Displays exact date, tithi label, and days-away countdown badge (`Today`, `Tomorrow`, `In X days`), highlighting festivals within the next 7 days.

### 5. Personalization & UI
- **Multi-language Support**: Switch instantly between **Gujarati** (default), **Hindi**, and **English**.
- **Light & Dark Mode**: Follows system theme by default with a one-tap toggle in the app bar.
- **Material 3 Design** with custom saffron-orange seed color (`#E65100`), adaptive launcher icon, and native splash screen (including Android 12+).

---

## 📊 Choghadiya Reference

| Choghadiya | Gujarati | Hindi | Quality | Best For |
| --- | --- | --- | --- | --- |
| **Amrit** | અમૃત | अमृत | Auspicious | All auspicious work |
| **Shubh** | શુભ | शुभ | Auspicious | Ceremonies & new starts |
| **Labh** | લાભ | लाभ | Auspicious | Business & financial gain |
| **Chal** | ચલ | चर | Neutral / Travel | Travel & movement |
| **Udveg** | ઉદ્વેગ | उद्वेग | Inauspicious | Avoid major decisions; stressful |
| **Kaal** | કાળ | काल | Inauspicious | Avoid new ventures; unfavorable |
| **Rog** | રોગ | रोग | Inauspicious | Avoid health or major commitments |

---

## 🧮 How Calculations Work

- **Reference Location:** Configured to standard Gujarat coordinates (**Ahmedabad: `23.0225° N, 72.5714° E`**) in `lib/main.dart`.
- **Sunrise & Sunset (`lib/utils/sun_calculator.dart`):** Computed from day of year, equation of time, solar declination, and hour angle using standard zenith `90.833°`.
- **Choghadiya & Muhurat (`lib/models/choghadiya_model.dart`):**
  - Divides daytime (`sunrise` → `sunset`) and nighttime (`sunset` → `next sunrise`) into 8 equal segments each.
  - Maps weekday sequences for both day and night slots.
  - Computes **Rahu Kaal** (weekday-specific 1/8th day segment) and **Abhijit Muhurat** (8th of 15 daytime muhurtas).
- **Panchang & Festivals (`lib/utils/panchang_calculator.dart`):**
  - Estimates solar and lunar longitudes via Julian Day formulas.
  - Uses a `24°` ayanamsa offset to derive sidereal Rashi, Nakshatra, Panchak (Dhanishta 3rd pada to Revati), Vinchhudo (Vrishchik Rashi), Gujarati lunar month, and Vikram Samvat.

> **Note:** Panchang, tithi, and festival dates are calculated astronomically on-device as close approximations. For formal religious rituals, please cross-check with your local Panchang.

---

## 📁 Project Structure

```text
lib/
├── main.dart                         # App entry point, Material 3 theme, navigation & live Choghadiya screen
├── models/
│   └── choghadiya_model.dart         # ChoghadiyaSlot, TimeWindow, ChoghadiyaDayData & ChoghadiyaEngine
├── screens/
│   ├── tithi_calendar_screen.dart    # Interactive monthly Tithi calendar & detail card
│   └── festivals_screen.dart         # 365-day upcoming festivals list
└── utils/
    ├── app_data.dart                 # Localization strings (EN / GU / HI)
    ├── panchang_calculator.dart      # Tithi, Paksha, Rashi, Nakshatra, Panchak, Vinchhudo & festivals
    └── sun_calculator.dart           # On-device sunrise & sunset calculation
assets/
└── app_icon.png                      # App icon & splash image
```

---

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart SDK `^3.11.0`)
- **UI:** Material 3 (`useMaterial3: true`)
- **Packages:**
  - `intl` (`^0.20.3`) — Date and time formatting
  - `cupertino_icons` (`^1.0.8`) — iOS-style icons
- **Dev Tooling:**
  - `flutter_lints` (`^6.0.0`)
  - `flutter_launcher_icons` (`^0.14.4`)
  - `flutter_native_splash` (`^2.4.7`)

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) compatible with Dart `^3.11.0`
- Android Studio / Xcode / VS Code (depending on target platform)

### Run Locally
```bash
# Clone the repository
git clone https://github.com/fenilpatel-Builds/choghadiya_app.git
cd choghadiya_app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Build & Utilities
```bash
# Analyze code
flutter analyze

# Run tests
flutter test

# Regenerate launcher icons & splash screen (if assets/app_icon.png changes)
dart run flutter_launcher_icons
dart run flutter_native_splash:create

# Build Android APK
flutter build apk --release
```

---

## 📱 Supported Platforms

Configured for **Android**, **iOS**, **Web**, **macOS**, **Linux**, and **Windows**.

---

## 👤 Author

**Fenil Patel** — [@fenilpatel-Builds](https://github.com/fenilpatel-Builds)
