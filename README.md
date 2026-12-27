# BandungWeather

Monitoring Cuaca Kota Bandung. UI stage, using sample data only.

## How to run

Open a terminal in this folder, then:

    flutter create --platforms=android --org fishkannone3 --project-name bandung_weather .
    flutter pub get
    flutter run

The first command adds the `android/` folder. It keeps the files already here.
The Application ID will be `fishkannone3.bandung_weather`.

GPS needs these two lines in `android/app/src/main/AndroidManifest.xml`,
inside `<manifest>` and above `<application>`:

    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />

Optional check: `flutter analyze` and `flutter test`.

## Structure

    lib/main.dart             app and theme
    lib/app_colors.dart       palette from the design
    lib/models/               NotificationRule
    lib/data/dummy_data.dart  sample data
    lib/screens/              splash, main (bottom nav), home, monitoring,
                              notification form, notification list

## Done

- Splash screen that moves to Home after 3 seconds
- Beranda, Monitoring (with Riwayat), Atur Notifikasi
- Daftar Notifikasi: open it from "Notifikasi Aktif" on Beranda
- Bottom navigation
- GPS: nearest district on Beranda, with a warning outside Bandung
- Add, edit, delete with validation, DatePicker, SnackBar and AlertDialog

## Not yet

- Saving data after the app closes (SQLite)
- Weather API (Combine WeatherAPI, Open-Meteo, and open-sourced BMKG data, and compare)
- Add the internet permission to android/app/src/main/AndroidManifest.xml (needed for the release APK)
- Show current weather on Beranda
- Show weather per district on Monitoring
- Replace the sample history in Riwayat
- Show loading and error messages
- Real phone notifications
- Dark mode
- Search/filter
- Launcher icon, app label, release builds
