<div align="center">

<img src="docs/branding/icon-glowing-train.png" alt="Tadaaroj Almojarrad" width="150"/>

# 🚆 Tadaaroj Almojarrad — تدرج المجرد

### Salary Progression & Bare-Basic Calculation System for Egyptian National Railways

**منظومة تدرج الأساسي المجرد — الهيئة القومية لسكك حديد مصر**

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3.44+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows-3DDC84?logo=android&logoColor=white)
![Version](https://img.shields.io/badge/version-1.1.0-blue)
![Status](https://img.shields.io/badge/status-production-success)
![Offline First](https://img.shields.io/badge/offline--first-✓-orange)

<br/>

A premium, offline-first Flutter application that calculates the full **“Bare Basic” (الأساسي المجرد)** salary progression for railway employees — used as the official basis for **pension calculation**. It replaces manual, error-prone spreadsheet work with a fast, animated, Arabic-first experience that runs on **Android** and **Windows**.

</div>

---

## 📖 Table of Contents

- [About the App](#-about-the-app)
- [Key Features](#-key-features)
- [Screenshots](#-screenshots)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Configuration (Supabase)](#-configuration-supabase)
- [Building the App](#-building-the-app)
- [Local Database & Privacy](#-local-database--privacy)
- [Architecture Notes](#-architecture-notes)
- [Author](#-author)
- [License](#-license)

---

## 🎯 About the App

**Tadaaroj Almojarrad** (تدرج المجرد) is a specialized payroll/progression engine built for the **Human Resources sector of the Egyptian National Railways (Tanta)**. Given an employee’s hire date, initial basic salary and a set of career events, it reconstructs the entire year-by-year progression of their **bare basic salary** — the figure used to compute the retirement pension.

The app is designed around three principles:

1. **Accuracy first** — a modular, testable calculation engine encodes the progression rules (periodic increments, promotions, incentives, settlements, reports and deprivations).
2. **Offline by default** — every core function works with **no internet connection**, from the very first launch.
3. **Official output** — generates a print-ready PDF with the official railway letterhead, audit stamps and signature fields.

> 👨‍💼 **Designed & developed by Eng. Marwan Elhebishy**

---

## ✨ Key Features

### 🧮 Calculation Engine
- Full **Bare Basic (الأساسي المجرد)** progression calculation, year by year.
- Handles all career events:
  - **تعيين** — Hiring / initial state
  - **دورية** — Periodic increment
  - **ترقية** — Promotion (with new grade & new periodic amount)
  - **تشجيعية** — Incentive allowance
  - **تسوية** — Settlement
  - **تقرير وسط / ضعيف** — Medium (75%) / Poor (50%) performance report
  - **حرمان** — Deprivation (0%)
- Options to **advance the first periodic date** and **freeze the bare basic** until the first promotion/incentive.
- Automatic **forecast** for future years (clearly marked as estimated).
- Lightweight summary: final bare basic, final degree, first periodic year, and totals.

### 👤 Employee Management
- Instant **search by SAP ID** or **by name**.
- Rich employee profile card: SAP ID, name, hire date, birth date, region, sector and job title.
- **Edit hire date** inline when the source data needs correction.
- **Recent history** — auto-saves up to 50 calculations, with restore and clear.

### 🖨️ Official PDF & Printing
- Pixel-perfect **A4 PDF** with the official **Egyptian National Railways** letterhead.
- Fully **RTL Arabic** layout using the Tahoma typeface and the railway logo.
- Adaptive font sizing so long progressions still fit on one page.
- **Digital verification stamp**, audit footer, and signature fields (prepared by / reviewed by / approved by).
- Arabic-Indic numerals throughout the document.
- Direct **print preview** and system printing.

### 🎨 Premium Arabic-First UI
- Beautiful animated **splash screen** (ripple, light-sweep, progress).
- Glassmorphism / premium surfaces, custom Cairo & Tahoma typography.
- **Responsive** layouts — dedicated mobile and desktop experiences.
- Interactive **“About the Developer”** card (holographic 3D, flip & liquid-glass effects).

### 🔐 Device Management (optional, online)
- First-run **display-name** prompt.
- Background **installation registration** to Supabase (no login required).
- Remote **access control** — an installation can be blocked; the decision is cached locally and enforced **even offline**.
- Privacy-respecting: only generic device metadata is sent (no IMEI, serial, location or contacts).

---

## 📸 Screenshots

### 🖥️ Windows — Desktop Experience

| Salary Progression Engine | Official PDF Preview & Print |
|:---:|:---:|
| <img src="docs/screenshots/desktop-progression.png" width="100%"/> | <img src="docs/screenshots/desktop-pdf.png" width="100%"/> |

### 📱 Android — Mobile Experience

<p align="center">
  <img src="docs/screenshots/mobile-progression.png" width="320"/>
  &nbsp;&nbsp;&nbsp;
  <img src="docs/screenshots/mobile-pdf.png" width="320"/>
</p>

<sub>Left: mobile salary progression · Right: mobile PDF preview &amp; print</sub>

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | [Flutter](https://flutter.dev) 3.44+ / Dart 3.12+ |
| **State Management** | [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) (Cubit) + [`equatable`](https://pub.dev/packages/equatable) |
| **Local Database** | [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi) + [`sqlite3_flutter_libs`](https://pub.dev/packages/sqlite3_flutter_libs) (SQLite on Android & Windows) |
| **PDF & Printing** | [`pdf`](https://pub.dev/packages/pdf) + [`printing`](https://pub.dev/packages/printing) |
| **Backend (optional)** | [`supabase_flutter`](https://pub.dev/packages/supabase_flutter) + [`http`](https://pub.dev/packages/http) (REST, RLS-scoped) |
| **Utilities** | `path_provider`, `path`, `intl`, `uuid`, `package_info_plus`, `device_info_plus`, `url_launcher`, `cupertino_icons` |
| **Tooling** | `flutter_launcher_icons`, `flutter_native_splash`, `flutter_lints` |
| **Windows Installer** | [Inno Setup](https://jrsoftware.org/isinfo.php) 6 |

---

## 📂 Project Structure

```
tadaaroj_almojarrad/
├── android/                  # Android platform project & signing config
├── assets/
│   ├── database/             # Bundled SQLite employee database
│   ├── fonts/                # Cairo, Tahoma, Arial
│   └── images/               # Logos & splash artwork
├── docs/                     # Design, UI/UX & Supabase documentation
├── installer_output/         # Generated Windows installer & ISO (git-ignored)
├── lib/
│   ├── core/                 # Theme, colors, strings, assets, shared widgets
│   ├── features/             # Feature modules (splash, salary, history, print)
│   ├── models/               # Employee, SpecialEvent, Calculation models
│   ├── services/             # Database, Supabase, installation sync
│   │   └── engine/           # Modular calculation engine
│   ├── app.dart
│   └── main.dart
├── scripts/                  # Build & asset-generation scripts
├── windows/                  # Windows runner, icon & resources
├── installer_setup.iss       # Inno Setup installer script
├── pubspec.yaml
└── README.md
```

### Architecture at a glance

```mermaid
flowchart TD
    UI[Flutter UI<br/>Splash · Search · Progression · Print] --> BLoC[Cubit / BLoC State]
    BLoC --> Engine[Salary Calculation Engine]
    BLoC --> DB[(SQLite<br/>employees · history)]
    BLoC --> Sync[Installation Sync Service]
    Sync -->|optional| Supabase[(Supabase<br/>RLS + RPC)]
    Engine --> Models[Calculation Models]
    UI --> PDF[PDF Generator]
    PDF --> Print[Print / Preview]
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** `3.44+` with Dart `3.12+`
- **Android Studio / SDK** (for Android builds)
- **Visual Studio 2022** with the *Desktop development with C++* workload (for Windows builds)
- **Inno Setup 6** (optional — only to build the Windows installer)

```bash
flutter --version
flutter doctor
```

### Install & run

```bash
git clone https://github.com/Marwan4444/Tadaaroj-Almojarrad.git
cd Tadaaroj-Almojarrad
flutter pub get
flutter run -d windows    # or: flutter run -d <android-device-id>
```

---

## ⚙️ Configuration (Supabase)

The backend is **optional**. Without configuration, the app runs fully offline and simply skips installation sync.

Configuration is injected at build time via `--dart-define` (never hard-coded):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxxxxxx
```

- Use the **public** `publishable` (or legacy `anon`) key only — **never** `service_role` or a secret key.
- Apply the SQL schema in [`docs/supabase_installations_schema.sql`](docs/supabase_installations_schema.sql) to enable RLS, the insert policy and the scoped RPCs.
- See [`docs/supabase.md`](docs/supabase.md) for full setup and troubleshooting.

---

## 🏗 Building the App

### Android

```bash
# Universal signed APK
flutter build apk --release

# Per-architecture APKs (smaller downloads)
flutter build apk --release --split-per-abi
```

- Release signing reads `android/key.properties` (kept out of Git) and the private keystore.
- Application ID: `com.elhebishy.tadaaroj_almojarrad` — **must stay constant** to keep updates compatible.

### Windows

```bash
flutter build windows --release
```

Output: `build/windows/x64/runner/Release/tadaaroj_almojarrad.exe`

### Windows Installer (Inno Setup)

```bash
# from the project root, with Inno Setup 6 installed
ISCC.exe installer_setup.iss
```

Output: `installer_output/Setup_Tadaaroj_Almojarrad_v1.1.0.exe`

---

## 🗄 Local Database & Privacy

The app uses a **local SQLite database** (`assets/database/salary_system.db`) containing the employee directory used for offline lookups:

| Table | Purpose |
|---|---|
| `employees` | SAP ID, name, hire date, birth date, region, sector, job title |
| `bonus_rules` | Progression / allowance rule definitions |
| `progression_history` | Locally cached recent calculations (created at runtime) |
| `app_installation` | Anonymous installation record for optional device management |

> ⚠️ **Privacy notice:** the production employee database contains real personal data and is **not included** in this public repository. It is distributed separately to authorized personnel only. To run with real data, place `salary_system.db` in `assets/database/` locally (see [`assets/database/README.md`](assets/database/README.md)). Without it, the app still builds and runs with an empty employee directory.

When Supabase sync is enabled, the app sends **only** anonymous installation metadata (random install ID, platform, device manufacturer/model, OS & app version). It never sends employee data, search terms, SAP numbers or calculation results.

---

## 🧠 Architecture Notes

The calculation engine is intentionally **modular and testable**, orchestrated by `SalaryCalculationEngine`:

- **`HireStateCalculator`** — derives the initial hire state and first periodic year.
- **`TimelineBuilder`** — builds the chronological event timeline.
- **`ProgressionSimulator`** — runs the year-by-year financial simulation and applies events.
- **`JobDegreeHelper`** — maps grades and degree transitions.
- **`EngineComplianceOptions` / `EngineEvents`** — behaviour flags and event typing.

This separation keeps business rules independent from the UI and makes the engine easy to unit-test and extend.

---

## 👨‍💻 Author

<div align="center">

**Eng. Marwan Elhebishy**
_Designed & Developed with care for the Egyptian National Railways — Tanta HR Sector_

[![GitHub](https://img.shields.io/badge/GitHub-Marwan4444-181717?logo=github)](https://github.com/Marwan4444)

</div>

---

## 📄 License

**All rights reserved © 2026 — Eng. Marwan Elhebishy.**

This application and its source code are proprietary. Redistribution, modification or commercial use without explicit written permission from the author is not allowed.

<div align="center">

---

⭐ **If this project helped you, consider giving it a star!**

Made with ❤️ in Egypt 🇪🇬

</div>
