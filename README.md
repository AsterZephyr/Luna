<p align="center">
  <img src="https://img.shields.io/badge/platform-iOS_17+-FF6B6B?style=flat-square&logo=apple" alt="Platform">
  <img src="https://img.shields.io/badge/watchOS-10+-FF6B6B?style=flat-square&logo=apple" alt="watchOS">
  <img src="https://img.shields.io/badge/Swift-5.9-orange?style=flat-square&logo=swift" alt="Swift">
  <img src="https://img.shields.io/badge/UI-SwiftUI-blue?style=flat-square" alt="SwiftUI">
  <img src="https://img.shields.io/badge/storage-SwiftData-green?style=flat-square" alt="SwiftData">
  <img src="https://img.shields.io/badge/license-MIT-lightgrey?style=flat-square" alt="License">
</p>

<h1 align="center">Luna</h1>
<p align="center"><strong>Privacy-first women's health tracker for iOS & watchOS</strong></p>
<p align="center">All data stays on your device. No accounts. No servers. No ads.</p>

---

## Overview

Luna is a comprehensive, open-source women's health management app built entirely with SwiftUI and SwiftData. It covers the full spectrum of female health — from period tracking to pregnancy to parenting — with a clean, ad-free experience.

```mermaid
graph LR
    A[Period Tracking] --> B[Fertility Planning]
    B --> C[Pregnancy]
    C --> D[Parenting]
    style A fill:#FF6B6B,color:#fff
    style B fill:#A855F7,color:#fff
    style C fill:#F97316,color:#fff
    style D fill:#22C55E,color:#fff
```

## Features

### Four Life-Stage Modes

Luna adapts its entire interface based on your current life stage:

```mermaid
flowchart TD
    subgraph Period["Period Mode"]
        P1[Smart Calendar]
        P2[Cycle Prediction]
        P3[Pain Diary]
        P4[Medication Reminders]
    end

    subgraph Fertility["Fertility Mode"]
        F1[Ovulation Prediction]
        F2[BBT Charting]
        F3[Fertility Window]
    end

    subgraph Pregnancy["Pregnancy Mode"]
        G1[Week-by-week Progress]
        G2[Prenatal Checklist]
        G3[Food Safety Guide]
        G4[Fetal Movement Counter]
    end

    subgraph Parenting["Parenting Mode"]
        R1[Baby Growth Curve]
        R2[Milestone Tracker]
        R3[Vaccine Schedule]
        R4[Growth Timeline]
    end

    Period --> Fertility --> Pregnancy --> Parenting
```

### Core Capabilities

| Feature | Description |
|---------|-------------|
| **Cycle Prediction** | Weighted-average algorithm adapting to your unique patterns |
| **Pain Management** | 1-10 pain diary with smart medication interval reminders |
| **Medication Reminders** | Ibuprofen (8h), contraceptives (24h), or custom intervals |
| **Monthly Health Report** | Auto-generated insights with trend charts |
| **Shareable Summary** | Export cycle stats as a beautiful image card |
| **Apple Watch** | Period countdown + medication status on your wrist |
| **Home Screen Widget** | Glanceable period & medication countdown |
| **HealthKit Integration** | Sync weight & cycle data with Apple Health |
| **Privacy Lock** | Face ID / Touch ID protection |

### Period-Aware Theme

The entire app shifts to a warm tone during period days — subtle visual comfort when you need it.

## Architecture

```mermaid
graph TD
    subgraph Presentation["Presentation Layer"]
        Views[SwiftUI Views]
        VM[ViewModels]
        Theme[LunaTheme]
    end

    subgraph Domain["Domain Layer"]
        Prediction[PredictionEngine]
        Notification[NotificationService]
        Health[HealthKitService]
        Auth[AuthService]
        Export[DataExportService]
    end

    subgraph Data["Data Layer"]
        Models[SwiftData Models]
        SwiftData[(SwiftData Store)]
    end

    Views --> VM
    VM --> Prediction
    VM --> Models
    Views --> Theme
    Notification --> Models
    Health --> Models
    Models --> SwiftData
```

### Project Structure

```
Luna/
├── App/                    # App entry point, ContentView, tab routing
├── Models/                 # SwiftData @Model definitions
│   ├── Cycle.swift         # Period cycle records
│   ├── DailyLog.swift      # Daily symptoms, mood, pain level
│   ├── Medication.swift    # Medication definitions & intervals
│   ├── MedicationLog.swift # Dose tracking history
│   ├── UserSettings.swift  # Preferences & app mode
│   └── ...
├── ViewModels/             # Business logic
│   ├── CalendarViewModel.swift
│   └── PredictionEngine.swift
├── Views/
│   ├── Calendar/           # Main calendar & day cells
│   ├── Record/             # Daily recording (symptoms, pain, weight)
│   ├── Analysis/           # Charts, monthly report
│   ├── Health/             # Medication reminders, habits, weight
│   ├── Fertility/          # BBT chart, fertility calendar
│   ├── Pregnancy/          # Prenatal checks, food safety
│   ├── Parenting/          # Baby growth, milestones, vaccines
│   ├── Settings/           # Preferences, data export, sharing
│   ├── Onboarding/         # First-launch setup
│   └── Components/         # Shared UI (theme, buttons, modifiers)
├── Services/               # System integrations
│   ├── NotificationService.swift
│   ├── HealthKitService.swift
│   ├── AuthService.swift
│   └── DataExportService.swift
├── Resources/              # Assets, Info.plist, entitlements
LunaWatch/                  # watchOS companion app
LunaWidget/                 # Home screen widget
LunaTests/                  # Unit tests
project.yml                 # XcodeGen project definition
```

## Tech Stack

```mermaid
graph LR
    subgraph Apple["Apple Frameworks"]
        SwiftUI
        SwiftData
        WidgetKit
        HealthKit
        WatchKit
        UserNotifications
        LocalAuthentication
        Charts["Swift Charts"]
    end

    subgraph Tools["Build Tools"]
        XcodeGen
        Xcode16["Xcode 16"]
    end
```

| Layer | Technology |
|-------|-----------|
| UI | SwiftUI + Swift Charts |
| Storage | SwiftData (on-device) |
| Widget | WidgetKit |
| Watch | WatchKit + SwiftUI |
| Health | HealthKit |
| Auth | LocalAuthentication (Face ID) |
| Notifications | UserNotifications |
| Project | XcodeGen |

## Requirements

- iOS 17.0+
- watchOS 10.0+
- Xcode 16.0+
- Swift 5.9+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Getting Started

### 1. Clone

```bash
git clone https://github.com/FrankHXZ/Luna.git
cd Luna
```

### 2. Generate Xcode Project

```bash
brew install xcodegen  # if not installed
xcodegen generate
```

### 3. Open & Run

```bash
open Luna.xcodeproj
```

Select the `Luna` scheme, pick a simulator (iPhone 17 Pro recommended), and hit Run.

For the Watch app, select the `LunaWatch` scheme with a watchOS simulator.

### 4. Real Device (Free Account)

Luna works with a free Apple Developer account:

1. Open project settings in Xcode
2. Select your Personal Team under Signing
3. Build & run on your device (re-sign every 7 days)

## Prediction Algorithm

The cycle prediction engine uses an adaptive weighted-average model:

```mermaid
graph TD
    A[Collect Last N Cycles] --> B[Apply Recency Weights]
    B --> C[Calculate Weighted Average]
    C --> D[Predict Next Period]
    D --> E[Schedule Pain Reminder]

    B --> |"Recent cycles<br/>weighted 2x"| C
    E --> |"If avg pain >= 4<br/>remind night before"| F[Smart Notification]
```

- Recent cycles are weighted more heavily than older ones
- Automatically adapts as more data is collected
- Pain prediction triggers only when historical average pain >= 4/10
- Reminder fires at 21:00 the night before predicted period start

## Screenshots

> Coming soon — contributions welcome!

## Privacy

Luna takes a **zero-server** approach to privacy:

- All data stored locally via SwiftData
- No network requests (except optional HealthKit sync to Apple Health)
- No analytics, no tracking, no telemetry
- Face ID lock available for sensitive data
- Your health data never leaves your device

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- SwiftUI declarative patterns
- Immutable data (create new, don't mutate)
- Small files (200-400 lines typical, 800 max)
- Conventional commits (`feat:`, `fix:`, `refactor:`, `docs:`, `test:`)

## Roadmap

- [ ] iCloud sync via CloudKit
- [ ] iPad layout optimization
- [ ] Watch Complications
- [ ] Siri Shortcuts integration
- [ ] Localization (English, Japanese)
- [ ] Data import/export (CSV)

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">Built with SwiftUI</p>
