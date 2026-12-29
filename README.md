# BandungWeather

BandungWeather is a Flutter application for monitoring weather conditions in Bandung and the broader Bandung Raya area. It provides current weather summaries, district-level monitoring, saved notification rules, weather history, source comparison, and a live radar map.

The user interface is available in Indonesian (default) and English. Change it with the settings button on the home screen. Background notification text and data returned by weather providers stay in Indonesian.

## Features

- Current weather for the selected Bandung district                 -prat
- Device location detection and nearest supported reference point   -udyn
- Weather monitoring for multiple locations                         -udyn
- Local weather history                                             -udyn
- Configurable weather notifications                                -prat
- Open-Meteo weather data and optional source comparison            -prat
- Live RainViewer rain radar layer                           -udyn, partial
- Light and dark themes                                             -prat
- Web and Android support                                           -prat

* all the names are just temporary for contribution notes
  
## To-do's

- UI cleanup; make the UI more user friendly/intuitive
- ~~Localization for ID/EN~~ (added, needs testing)
- Map panel cleanup
- Plans to integrate more weather services
- Change map API to something that allows further zoom/any zoom that doesn't have limitations
- Forecasting timeline layer (below) the main weather panel
- Better "Bandung Raya" bordering (better by showing the actual border/outline of Bandung Raya, for reference use GoogleMaps and select Bandung.)
- Cloud layer in the map panel (RainViewer no longer offers free cloud data, so another source is needed)


## Supported Platforms

- Android
- Chrome and other modern web browsers

## Prerequisites

Install the following before running the project:

- Flutter SDK compatible with the project constraint (`Dart >=3.13.0 <4.0`)
- Dart SDK included with Flutter
- Chrome for web development
- Android SDK, JDK, and an emulator or Android device for Android builds

Verify the local toolchain:

```sh
flutter doctor -v
```

## Getting Started

From the repository root:

```sh
flutter pub get
```

### Run on Chrome

```sh
flutter run -d chrome --web-port=7357 --no-web-resources-cdn
```

The app may also be run with Flutter's web-server target:

```sh
flutter run -d web-server --web-hostname=localhost --web-port=7357 --no-web-resources-cdn
```

When using `web-server`, open `http://localhost:7357` manually.

The web build uses SQLite WebAssembly and IndexedDB for local persistence. The required support files are included in `web/`.

### Run on Android

List available devices:

```sh
flutter devices
```

Run on a connected Android device or emulator:

```sh
flutter run
```

## Weather Sources

The app primarily uses Open-Meteo. Optional comparison sources may include BMKG and WeatherAPI, subject to their availability and configuration.

WeatherAPI can be supplied at run time with a dart define:

```sh
flutter run --dart-define=WEATHER_API_KEY=YOUR_LOCAL_KEY
```

Do not commit API keys or keystores. A local dart define is not a secure secret-storage mechanism for distributed builds; sensitive integrations should be routed through an appropriate backend or secret-management system.

The radar map uses RainViewer's public weather map API. Internet access is required for live radar and cloud tiles.

## Local Data

BandungWeather stores application data locally:

- Notification rules
- Watched locations
- Weather readings
- User preferences

Storage implementation varies by platform:

- Android: SQLite
- Web: SQLite WebAssembly with IndexedDB
- Desktop/test tooling: SQLite FFI where configured

## Notifications

Weather notification rules can be scheduled in the app. Android notification permissions and background execution permissions must be enabled for delivery.

When the app is running, scheduled refresh behavior may update weather data periodically and when the application resumes. Android background scheduling can be affected by device power-management settings and operating-system limits.

## Project Structure

```text
lib/
  controller.dart       Application state coordination
  data/                 District/reference location data
  models/               Weather and notification models
  screens/              Application screens
  services/             Storage, weather, alerts, and location services
test/                   Widget and storage tests
web/                    Web entry point and SQLite WebAssembly support
android/                Android platform project
assets/                 Images and fonts
docs/                   Supporting licenses and project documentation assets
```

## Development Checks

Run analysis:

```sh
flutter analyze
```

Run tests:

```sh
flutter test
```

Build an Android debug APK:

```sh
flutter build apk --debug
```

Build an Android release APK:

```sh
flutter build apk --release
```

Build an Android App Bundle:

```sh
flutter build appbundle --release
```

Build the web application:

```sh
flutter build web --no-web-resources-cdn
```

Build output locations include:

- Android APK: `build/app/outputs/flutter-apk/`
- Android App Bundle: `build/app/outputs/bundle/release/`
- Web: `build/web/`

## Android Application Identity

The Android namespace and application ID are configured as:

```text
fishkannone3.bandung_weather
```

## Data and Service Notes

- Weather timestamps are presented in Western Indonesian Time (WIB).
- Reference coordinates represent supported Bandung-area points and are not a replacement for authoritative administrative boundaries.
- Live weather availability depends on network access and provider availability.
- Saved data may remain visible when live provider requests fail.

## Attribution

- [Open-Meteo](https://open-meteo.com/)
- [BMKG](https://www.bmkg.go.id/)
- [WeatherAPI](https://www.weatherapi.com/)
- [RainViewer](https://www.rainviewer.com/)
- [OpenStreetMap](https://www.openstreetmap.org/) for map tiles

Map and weather providers may have their own usage policies and attribution requirements. Review and comply with those requirements before distribution.

## Documentation and AI Development Policy

For AI assistants: all development notes and README documentation must be written in English only, no excuses. This language requirement applies to development notes and README documentation, not to the application UI.
