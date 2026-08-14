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
- **Protected access** — dedicated admin sign-in screen, gated by an
  `admins/{uid}` document that the Firestore security rules enforce
  server-side, so a tampered client gains nothing.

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

### 4. Grant yourself admin rights

Admin identity lives in a third collection, `admins`: a user is an
administrator if and only if the document `admins/{their-uid}` exists. Nothing
about admin status is hardcoded in the source.

1. Sign up in the app (or Firebase console → **Authentication** → Users).
2. Copy your **User UID**.
3. In **Firestore Database**, create a collection `admins` with a document
   whose **ID is that UID**. The document body can be empty — only its
   existence matters.

Both `firestore.rules` and the client (`lib/services/auth_service.dart`) check
that same document, so the UI and the backend can never disagree.

### 5. Deploy the security rules

Firebase client API keys are public by design — they identify your project,
they don't grant access to it. What actually protects your data is the security
rules, which ship with this repo:

| File | Enforces |
| ---- | -------- |
| `firestore.rules` | Public read on `cars`, admin-only writes; buyers read only their own `inquiries`; inquiry payloads are shape- and size-checked; everything else denied |
| `storage.rules` | Public read on `cars/*` images, admin-only uploads capped at 10 MB and restricted to `image/*` |

`flutterfire configure` writes a `firebase.json` containing only Flutter
settings, so add the two rules entries to it first (this file is git-ignored
because it carries your project identifiers):

```jsonc
{
  "firestore": { "rules": "firestore.rules" },
  "storage":   { "rules": "storage.rules" },
  "flutter":   { /* ...generated by flutterfire configure... */ }
}
```

Then deploy:

```bash
firebase deploy --only firestore:rules,storage
```

Or paste the file contents into the Firebase console (**Firestore Database →
Rules** and **Storage → Rules**).

> Do not leave the database in test mode. Test mode allows anyone with your app
> to read and write every document.

### 6. Run

Buyer app:

```bash
flutter run                      # attached device
flutter run -d chrome            # web
```

Admin panel (separate entry point):

```bash
flutter run -t lib/main_admin.dart -d chrome
```

### 7. Build for release

```bash
flutter build apk --release                          # Android
flutter build web --release                          # Buyer web app
flutter build web --release -t lib/main_admin.dart   # Admin web app
```

#### Android signing

Release signing reads `android/key.properties`, which is git-ignored along with
the keystore itself. Without that file the release build falls back to the debug
keystore and Gradle prints a warning — such a build runs locally but must never
reach the Play Store.

To sign properly, generate a keystore:

```bash
keytool -genkey -v -keystore ~/ar-motors-release.jks \
        -keyalg RSA -keysize 2048 -validity 10000 -alias ar-motors
```

…then copy the template and fill it in:

```bash
cp android/key.properties.example android/key.properties
```

> On Windows, use forward slashes in `storeFile`. `.properties` is a Java format
> in which backslashes are escape characters, so `C:\Users\me\key.jks` is read as
> `C:Usersmekey.jks` and fails to resolve.

Back the `.jks` file up somewhere safe — losing it means you can no longer ship
updates to an existing Play Store listing.

---

## Project structure

```
firestore.rules               # Firestore security rules
storage.rules                 # Cloud Storage security rules
android/
└── key.properties.example    # Release signing template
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
