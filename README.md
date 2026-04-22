## Detrack Foreground Tracker

- Start and stop tracking from the main screen.
- Fetch destination coordinates from a Firebase HTTP function before tracking
	starts.
- Graceful location permission handling:
	- location service disabled
	- permission denied
	- permission denied forever
- Foreground-only tracking behavior:
	- tracking runs only while the app is open
	- minimizing the app stops tracking completely
- Poll location every 5 seconds.
- Use cached `lastKnownPosition` first for faster polling, then fall back to
	`getCurrentPosition` only when no cached location exists.
- Persist points locally with sembast.
- Filter list by most recent 5, 10, 15, or 20 readings.

## Stored Data Structure

Each saved location point contains:

- `timestamp`: when the reading was captured
- `latitude`: device latitude
- `longitude`: device longitude
- `distance`: distance from the target destination in meters

## Architecture

The app uses a data-domain-presentation structure with Cubit for state
management and `get_it` + `injectable` for dependency injection.

### Frontend

- Presentation:
	- Cubit in `lib/presentation/cubit`
	- main screen in `lib/presentation/pages/tracking_page.dart`
- Domain:
	- entities in `lib/domain/entities`
	- repository contract in `lib/domain/repositories/tracking_repository.dart`
- Data:
	- remote datasource for Firebase function calls
	- local datasource using sembast
	- repository implementation
	- device location service wrapper
- Core:
	- DI setup in `lib/core/di`
	- app config in `lib/core/config/app_config.dart`
	- Haversine distance utility in `lib/core/utils/distance_calculator.dart`

### Dependency Injection

The project uses annotation-based dependency injection:

- `get_it` as the service locator
- `injectable` for annotations such as `@lazySingleton`
- `build_runner` + `injectable_generator` to generate `injection.config.dart`

If you add or change injectable classes, regenerate DI config with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Backend

- Firebase Functions v2 in `functions/index.js`
- Public HTTP endpoint: `nearestAttraction`
- Backend flow:
	1. Extract caller IP from request headers
	2. Resolve approximate coordinates using IP geolocation
	3. Find nearest tourist attraction from the configured dummy list
	4. Return destination coordinates as JSON

Sample response:

```json
{
	"id": "001",
	"target_lat": 1.265,
	"target_lng": 103.695
}
```

## Setup

### 1. Install Flutter dependencies

```bash
flutter pub get
```

### 2. Install Firebase Functions dependencies (Steps 2 through 4 can be skipped as the function was already deployed to Firebase. Only proceed if you have changes or want to host your own.)

From the project root:

```bash
cd functions
npm install
```

### 3. Configure Firebase project

Update `.firebaserc` with your Firebase project ID:

```json
{
	"projects": {
		"default": "your-project-id"
	}
}
```

### 4. Deploy the function

```bash
cd functions
firebase deploy --only functions
```

The function is configured with public invocation so the Flutter app can call
it directly without authentication.

## Running the App

The app reads the function URL from `--dart-define`.

Example:

```bash
flutter run --dart-define=NEAREST_ATTRACTION_URL=https://us-central1-your-project-id.cloudfunctions.net/nearestAttraction
```

If you do not pass a value, the app falls back to the default URL defined in
`lib/core/config/app_config.dart`.

## Tracking Behavior

1. Tap `Start Tracking`
2. App validates location permissions and services
3. App calls the Firebase function and stores the returned destination
4. App polls location every 5 seconds
5. Each poll reads cached last-known location first
6. Distance is calculated with the Haversine formula
7. Each point is stored in sembast and shown in the list
8. If the app is minimized, tracking stops
9. Tap `Stop Tracking` to end tracking manually
10. Tap `Clear Points` to remove all stored points when tracking is not active

## UI Details

- Top-center controls:
	- `Start Tracking` / `Stop Tracking`
	- `Clear Points`
- `Clear Points` is disabled when:
	- tracking is active
	- the app is busy
	- there are no saved points
- Collection list shows:
	- human-readable timestamp
	- latitude and longitude
	- formatted distance
- Distance formatting rules:
	- under 1000 meters: `m`
	- 1000 meters and above: `km`
	- grouped digits where applicable, such as `1,250 m` or `12.4 km`

## Platform Notes

- Android location permissions are configured in
	`android/app/src/main/AndroidManifest.xml`
- iOS location permission text is configured in `ios/Runner/Info.plist`

## Validation

Useful commands:

```bash
flutter analyze
flutter test
```

## Design Decisions

- BLoC owns tracking state, lifecycle handling, storage refresh, and user
	feedback messages.
- `injectable` keeps dependency registration maintainable as the app grows.
- `sembast` is a good fit for local, lightweight structured storage.
- Cached location polling keeps the 5-second loop responsive and avoids waiting
	for a fresh GPS fix every time.
- The Firebase function is public because the mobile app calls it directly.
