# AR MOTORS

A cross-platform car marketplace built with Flutter and Firebase.

AR MOTORS is a full-featured used- and new-car listing app: buyers browse a live
catalog, filter by the specs that matter, save favourites, and send purchase
inquiries straight to the dealer. A separate web admin panel lets the dealer
manage inventory, track incoming leads, and review sales analytics — both
clients share the same Firestore backend and update in real time.

---

## Screenshots

| Catalog | Car details | Filters |
| :-----: | :---------: | :-----: |
| _screenshot coming soon_ | _screenshot coming soon_ | _screenshot coming soon_ |

| Favourites | Inquiry form | Admin dashboard |
| :--------: | :----------: | :-------------: |
| _screenshot coming soon_ | _screenshot coming soon_ | _screenshot coming soon_ |

> Drop your images into `docs/screenshots/` and replace the placeholders above,
> e.g. `![Catalog](docs/screenshots/catalog.png)`.

---

## Tech stack

| Layer | Choice |
| ----- | ------ |
| Framework | Flutter (Dart SDK ^3.11.5) |
| State management | Provider (`ChangeNotifier`, `MultiProvider`) |
| Authentication | Firebase Auth (email / password) |
| Database | Cloud Firestore (real-time streams) |
| File storage | Firebase Storage (car photos) |
| Charts | fl_chart |
| Typography | google_fonts (Nunito) |
| Local persistence | shared_preferences (theme & locale) |
| Images | cached_network_image, image_picker |
| Localization | flutter_localizations, intl — English & Russian |

Targets Android, iOS, Web, Windows and macOS from a single codebase.

---

## Features

### Buyer app (`lib/main.dart`)

- **Live catalog** — cars stream from Firestore and update without a refresh.
- **Search & filtering** — by brand, body type, fuel type, transmission, price
  range, year range, and a new/used toggle, with sorting by popularity, price
  and year.
- **Car detail view** — image gallery with page indicators, full spec sheet
  (engine volume, horsepower, mileage, colour, transmission), rating and
  description.
- **Favourites** — per-user saved listings with a live badge in the tab bar.
- **Inquiries** — send a purchase request tied to a specific car; track the
  status of everything you've submitted.
- **Accounts** — email/password sign-up and sign-in via Firebase Auth.
- **Light & dark themes** — user-selectable, persisted between launches.
- **Bilingual UI** — English and Russian, switchable at runtime.
- **Polished shell** — frosted-glass bottom navigation with animated tab
  transitions and unread badges.

### Admin panel (`lib/main_admin.dart`)

- **Responsive layout** — sidebar navigation on screens ≥ 900 px, bottom
  navigation on narrow ones.
- **Dashboard** — key inventory and lead metrics with bar-chart breakdowns.
- **Inventory management** — create, edit and delete listings, with multi-image
  upload to Firebase Storage.
- **Lead management** — review incoming inquiries, move them through their
  status pipeline, and **export to CSV** (UTF-8 BOM, so Excel reads Cyrillic
  correctly).
- **Protected access** — dedicated admin sign-in screen.

---

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart ^3.11.5
- A [Firebase](https://console.firebase.google.com/) project
- [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup)

### 1. Clone and install dependencies

```bash
git clone <your-repo-url>
cd car_sales_project
flutter pub get
```

### 2. Configure Firebase

Firebase configuration is **not** committed to this repository — you need to
connect your own project.

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart` plus the platform config files
(`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`).
If you'd rather fill them in by hand, copy the template:

```bash
cp lib/firebase_options.example.dart lib/firebase_options.dart
```

…then replace every `YOUR_*` placeholder with the values from
**Firebase console → Project settings → Your apps**.

### 3. Enable Firebase services

In the Firebase console, turn on:

- **Authentication** → Sign-in method → Email/Password
- **Cloud Firestore** → create a database
- **Storage** → create a default bucket

The app expects two Firestore collections, `cars` and `inquiries`; their
document shapes are defined in `lib/models/car.dart` and
`lib/models/inquiry.dart`.

> **Security rules:** Firebase client API keys are public by design — they
> identify your project, they don't grant access to it. Your data is protected
> by Firestore and Storage **security rules**, so write real ones before
> exposing the project publicly. Don't leave the database in test mode.

### 4. Run

Buyer app:

```bash
flutter run                      # attached device
flutter run -d chrome            # web
```

Admin panel (separate entry point):

```bash
flutter run -t lib/main_admin.dart -d chrome
```

### 5. Build for release

```bash
flutter build apk --release                          # Android
flutter build web --release                          # Buyer web app
flutter build web --release -t lib/main_admin.dart   # Admin web app
```

> The Android release build currently uses the debug signing config
> (`android/app/build.gradle.kts`). Set up a proper keystore and
> `android/key.properties` before shipping to the Play Store.

---

## Project structure

```
lib/
├── main.dart                 # Buyer app entry point
├── main_admin.dart           # Admin panel entry point
├── firebase_options.example.dart
├── models/                   # Car, Inquiry
├── data/
│   ├── app_state.dart        # Catalog, filters, favourites, inquiries
│   └── cars_data.dart        # Seed / demo data
├── services/
│   ├── auth_service.dart     # Firebase Auth wrapper
│   └── firestore_service.dart
├── screens/                  # Buyer-facing screens
├── widgets/                  # Shared widgets & theme
├── theme/                    # Theme and locale providers
└── admin/
    ├── admin_app.dart
    ├── screens/              # Dashboard, cars, inquiries, login
    ├── widgets/              # Car form dialog
    └── utils/                # CSV download helper (web)
```

---

## License

Released under the MIT License. See [LICENSE](LICENSE) for details.
