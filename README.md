# BandungWeather

BandungWeather is a Flutter application for monitoring weather conditions in Bandung and the broader Bandung Raya area. It provides current weather summaries, district-level monitoring, saved notification rules, weather history, source comparison, an hourly forecast, and a weather map with rain and cloud layers.

The user interface is available in Indonesian (default) and English. Change it with the settings button on the home screen. Background notification text and data returned by weather providers stay in Indonesian.

## Features

- Current weather for the selected Bandung district                 -prat
- Device location detection and nearest supported reference point   -udyn
- Weather monitoring for multiple locations                         -udyn
- Local weather history                                             -udyn
- Configurable weather notifications                                -prat
- Open-Meteo weather data and optional source comparison            -prat
- Live RainViewer rain radar layer                           -udyn, partial
- Hourly outlook with temperature and rain probability
- Cloud cover grid, district marker, and selectable basemap
- Light and dark themes                                             -prat
- Web and Android support                                           -prat

* all the names are just temporary for contribution notes
  
## To-do's

- ~~UI cleanup~~ (hourly cards, labelled layer controls, and map shortcuts)
- ~~Localization for ID/EN~~ (tested home and navigation in both languages, full translation review pending)
- ~~Map panel cleanup~~ (rain, cloud, and border toggles with independent status messages)
- ~~Plans to integrate more weather services~~ (ECMWF IFS via Open-Meteo and optional OpenWeather)
- Change map API to something that allows further zoom (OpenStreetMap and optional CARTO Voyager now support map zoom 5–20 in the UI. Higher-resolution radar remains open.)
- ~~Forecasting timeline layer (below) the main weather panel~~ (next 12 available hourly forecasts in WIB)
- ~~Better "Bandung Raya" bordering~~ (fit the existing GADM outlines to the panel and distinguish Bandung City from the four-region area)
- ~~Cloud layer in the map panel~~ (Open-Meteo model grid, not satellite imagery)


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

The app primarily uses Open-Meteo. The comparison sheet also requests BMKG and ECMWF IFS via Open-Meteo. WeatherAPI and OpenWeather are optional. The hourly panel shows upcoming times in WIB and marks tomorrow after midnight.

Supply either or both optional keys at launch with Dart defines:

```sh
flutter run --dart-define=WEATHER_API_KEY=YOUR_LOCAL_KEY --dart-define=OPENWEATHER_KEY=YOUR_OTHER_KEY
```

Do not commit API keys or keystores. A local dart define is not a secure secret-storage mechanism for distributed builds; sensitive integrations should be routed through an appropriate backend or secret-management system.

The radar map uses RainViewer's public weather map API. OpenStreetMap is the default basemap. Set `--dart-define=CARTO_BASEMAP_KEY=YOUR_LOCAL_KEY` with an authorized CARTO basemap key to reveal the map switcher. Zooming beyond native tile resolution enlarges existing tiles. RainViewer radar is limited to native zoom 7. The pin centers the selected reference point and the fit button restores the full region.

Enable Clouds to request a 6 × 5 grid of model cloud cover samples from Open-Meteo. Each shaded cell represents one sample, with darker cells indicating greater coverage. Grid cells can extend past the boundary. Tap refresh to reload the enabled weather layers. Internet access is required.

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
- [ECMWF IFS via Open-Meteo](https://open-meteo.com/en/docs/ecmwf-api)
- [OpenWeather](https://openweathermap.org/)
- [CARTO](https://carto.com/attributions) for Voyager tiles
- [GADM 4.0](https://gadm.org/) for the existing simplified boundaries (academic and non-commercial use)
- [RainViewer](https://www.rainviewer.com/)
- [OpenStreetMap](https://www.openstreetmap.org/) for map tiles

Map and weather providers may have their own usage policies and attribution requirements. Review and comply with those requirements before distribution.

## Documentation and AI Development Policy

For AI assistants: all development notes and README documentation must be written in English only, no excuses. This language requirement applies to development notes and README documentation, not to the application UI.
