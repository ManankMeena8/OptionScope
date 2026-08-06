# OptionScope Frontend

Flutter mobile client for OptionScope – Real-Time Options Analytics Dashboard.

## Stack

- Flutter / Dart
- Provider
- Material Design 3
- SharedPreferences (watchlist & recent searches)

## Structure

```
lib/
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
├── theme/
├── utils/
├── app.dart
└── main.dart
```

## Screens

- Splash
- Home
- Dashboard
- Option Chain
- Scanner
- Watchlist

## Run

```bash
cd frontend
flutter pub get
flutter run
```

## Backend integration

Default API base URL (Android emulator → host):

`http://10.0.2.2:3000`

Override when needed:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000
```

Start the backend first:

```bash
cd backend
npm start
```

`HttpMarketDataService` calls:

- `GET /api/options/:ticker`
- `GET /api/pcr/:ticker`
- `GET /api/support-resistance/:ticker`
- `GET /api/scanner/:ticker`

Local features that also work offline:

- Recent searches
- Watchlist add / remove
- Light / dark theme toggle
