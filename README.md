# Laundry Watch

A Flutter mobile app for IIUM students to check which washing machines and dryers in their Mahallah are **free** or **busy**, how many are free right now, and what they cost.

> **Prototype note:** All machine information is stored locally on the device with `shared_preferences`. The app does **not** connect to real washing machines and does **not** sync between different students' phones.

| | |
|---|---|
| **Course** | CSCI 4311 Mobile Application Development |
| **Semester** | Semester 1, 2026/2027 · Section 2 |
| **Topic** | #15 – Laundry Watch |
| **Version** | 1.0.0 |
| **Reference architecture** | Campus Buddy KICT lab app (setState, Navigator push/pop with results, `copyWith`, `Form` + validators) |

## Team

| Name | Matric No. |
|---|---|
| Muhammad Dinie Haiqal Bin Hamzah | 2312409 |
| Muhammad Faiz Nabil Bin Faizan | 2315641 |
| Muhammad Danish Asyraaf Bin Mohd Parid | 2313409 |
| Adam Muzzammil Bin Mohd Saiful Nizam | 2313233 |

## Screenshots

| Home | Detail | Add form (validation) | About |
|---|---|---|---|
| ![Home](screenshots/home.png) | ![Detail](screenshots/detail.png) | ![Form](screenshots/form_validation.png) | ![About](screenshots/about.png) |

*(Captured from the web build at phone size, 400 × 860.)*

## Features

- **Free machine count**: a banner on Home such as "4 of 7 Machines Free". It is recalculated whenever a machine changes.
- **Live search** by machine name, Mahallah or type (Washer/Dryer).
- **Filter chips**: All / Free / Busy / Favourite. These combine with search and sort.
- **Sort menu**: Name (A–Z) or Newest (by `createdAt`).
- **Full CRUD**: add, view, edit, and delete (with a confirmation dialog).
- **Free/Busy toggle** on the Detail screen.
- **Favourites**: tap the star on a card or on the Detail screen. Favourites appear under Pinned Machines on the About screen.
- **Status badges**: green FREE and red BUSY · *n* min.
- **Persistence**: every change is saved at once and is still there after the app is fully closed and reopened.

## Folder structure

```
laundry_watch/
├── lib/
│   ├── main.dart                      # App entry, navy Material 3 theme
│   ├── models/
│   │   └── laundry_machine.dart       # LaundryMachine (9 fields, toJson/fromJson, copyWith)
│   ├── data/
│   │   └── dummy_machines.dart        # 7 sample machines (first launch only)
│   ├── services/
│   │   └── laundry_storage.dart       # shared_preferences load/save
│   ├── screens/
│   │   ├── home_screen.dart           # List, count, search, filter, sort, FAB
│   │   ├── detail_screen.dart         # Details, Free/Busy toggle, favourite, edit, delete
│   │   ├── machine_form_screen.dart   # Add / Edit form with validation
│   │   └── about_screen.dart          # App, course, team, Pinned Machines
│   └── widgets/
│       ├── machine_card.dart          # Reusable card (Home + About)
│       └── status_badge.dart          # FREE / BUSY badge (E8)
├── test/
│   ├── laundry_storage_test.dart      # Model + storage unit tests
│   └── widget_test.dart               # Screen, CRUD, validation, filter, extension tests
├── screenshots/
├── pubspec.yaml
└── README.md
```

## How it works

1. **Startup**: `HomeScreen.initState()` calls `LaundryStorage.loadMachines()`.
   - Nothing saved yet → the 7 dummy machines are used.
   - Saved data is present → it is decoded with `jsonDecode` and rebuilt with `LaundryMachine.fromJson()`.
   - Saved data is corrupted → it is copied to a backup key and the dummy machines are used instead, so the app still opens.
2. **State**: the machine list lives in `_HomeScreenState` and is changed with `setState()`.
3. **Saving**: every add, edit, delete, Free/Busy change and favourite change calls `LaundryStorage.saveMachines()`. This encodes the list with `jsonEncode` and stores it under the key `laundry_machines`.
4. **Navigation**:
   - Add/Edit: `Navigator.push` opens the form, and the form returns the finished machine with `Navigator.pop(context, machine)`.
   - Detail: the Detail screen gets `onUpdate` / `onDelete` callbacks from Home, so each toggle is saved straight away.

## Dependencies

| Package | Purpose |
|---|---|
| `flutter` (SDK) | UI framework (Material 3) |
| `shared_preferences` ^2.5.6 | Local key-value storage for the machine list |
| `cupertino_icons` | Default icon font |
| `flutter_test`, `flutter_lints` (dev) | Testing and lint rules |

Developed and tested with Flutter 3.47.7 / Dart 3.13.5.

## Installation and running

```bash
# 1. Get packages
flutter pub get

# 2. Run on a connected Android device / emulator (or Chrome)
flutter run
```

Other useful commands:

```bash
flutter analyze     # static analysis
flutter test        # run all automated tests
flutter build apk   # build a release APK -> build/app/outputs/flutter-apk/app-release.apk
```

## Mandatory requirements checklist

- [x] **Core 1: Four screens and navigation.** Home, Detail, Add/Edit Form and About are all connected with `Navigator`.
- [x] **Core 2: Data model.** `LaundryMachine` has 9 fields (`id`, `name`, `mahallah`, `type`, `isFree`, `minutesLeft`, `price`, `isFavourite`, `createdAt`), a constructor, `toJson()` and `factory fromJson()`.
- [x] **Core 3: Full CRUD.**
  - Create: FAB → form → save.
  - Read: Home list and Detail screen.
  - Update: Edit keeps `id`, `createdAt` and `isFavourite`.
  - Delete: confirmation dialog first.
- [x] **Core 4: Local persistence.** Uses `shared_preferences`, `jsonEncode`/`jsonDecode` and the constant key `laundry_machines`. Data is loaded at startup and saved after every change.
- [x] **Core 5: Search and filter.** Live search on name, Mahallah and type, plus All/Free/Busy/Favourite filters. The two work together.
- [x] **Core 6: Form validation.** `Form` + `GlobalKey<FormState>` + `TextFormField` validators:
  - Name required.
  - Mahallah required.
  - Minutes must be a whole number ≥ 0.
  - Price must be a number ≥ 0.
  - Number keyboards for the numeric fields.
- [x] **Core 7: Reusable widget.** `MachineCard` is used on both the Home screen and the About screen (Pinned Machines).
- [x] **Topic #15: Free/Busy filter.**
- [x] **Topic #15: Free machine count.** It is calculated from the list each time the screen is built, never hardcoded.

## Extensions checklist (3 extensions for a 4-member group)

- [x] **E1 Favourite / Pin items.**
  - Star on each card and on the Detail screen.
  - Favourite filter on Home.
  - Pinned Machines section on About.
  - Favourite status is saved.
- [x] **E2 Sort menu.**
  - `PopupMenuButton` with Name (A–Z) and Newest (`createdAt`).
  - Works together with search and filters.
- [x] **E8 Status badge.**
  - `StatusBadge` widget: green FREE, red BUSY · *n* min.
  - Used on cards and on the Detail screen.

## Team contributions

| Member | Responsibilities | Files |
|---|---|---|
| **Dinie** (2312409) | Data model, dummy data, storage service, Home screen, search, Free/Busy filtering, free machine count | `models/laundry_machine.dart`, `data/dummy_machines.dart`, `services/laundry_storage.dart`, `screens/home_screen.dart` |
| **Faiz** (2315641) | Add/Edit form, form validation, delete confirmation, reusable MachineCard, **E1 Favourite** | `screens/machine_form_screen.dart`, `widgets/machine_card.dart`, delete dialog in `detail_screen.dart` |
| **Danish** (2313409) | Machine Detail screen, Free/Busy toggle, status updates, **E8 Status badge** | `screens/detail_screen.dart`, `widgets/status_badge.dart` |
| **Adam** (2313233) | About screen, Pinned Machines integration, **E2 Sorting**, UI consistency (theme), README | `screens/about_screen.dart`, sort menu in `home_screen.dart`, `main.dart` theme, `README.md` |

## Testing

`flutter analyze` reports no issues, and `flutter test` passes all 37 tests. The tests cover:

- **Unit tests:**
  - JSON round trip and `copyWith`.
  - Dummy data counts (7 / 4 free / 3 busy / 2 favourites).
  - Storage: empty, save/load, empty list kept, invalid data backed up.
- **Widget tests:**
  - Navigation to all four screens.
  - Add, edit and delete, including cancelling a delete.
  - Each validation rule.
  - Search by name, Mahallah and type.
  - Every filter, and search combined with a filter.
  - E1, E2 and E8.
  - The free count going up and down.
  - A small-phone layout with no overflow.
- **Persistence tests:** after each add, edit, delete, availability change and favourite change, the app is rebuilt from scratch and reloads from `SharedPreferences`.

Persistence was also checked by hand in the web build. A machine was marked FREE, the page was fully reloaded, and the change was still there.
