# BandungWeather Roadmap

Monitoring Cuaca Kota Bandung. Final project for Pemrograman Mobile, Itenas.

**Legend:** `[x]` done, `[ ]` to do. Percentages are the assessment weights.

## Phase 1: UI and navigation

- [x] Flutter project code with the design's colour palette
- [x] Splash Screen with logo, name and automatic redirect (5%)
- [x] Beranda (Home) page
- [x] Monitoring page with Riwayat tab
- [x] Atur Notifikasi (Form Input) page
- [x] Daftar Notifikasi (Data List) page
- [x] Bottom navigation and page navigation (10%)
- [ ] Run on an Android phone or emulator
- [ ] Fix layout issues and compare with the design (UI, 15%)

## Phase 2: Form and feedback

Code is written, but still needs testing on a device.

- [x] At least 5 inputs, including a DatePicker
- [x] Input validation and save button
- [x] SnackBar for save and delete results
- [x] AlertDialog to confirm deletion
- [ ] Test the form and validation (15%)
- [ ] Test SnackBar and AlertDialog (10%)

## Phase 3: CRUD and local storage (25%)

- [x] Add, view, edit and delete (temporary, in memory)
- [ ] Add SQLite (`sqflite` package)
- [ ] Connect add, view, edit and delete to the database
- [ ] Confirm data is still there after closing the app

## GPS location

- [x] Detect location and pick the nearest district
- [x] Warning panel when outside Kota Bandung
- [ ] Add the location permissions to `AndroidManifest.xml`
- [ ] Test inside Bandung, outside Bandung, and with GPS off
- [ ] Verify district coordinates and the city boundary

## Phase 4: Weather API (optional feature)

Start this after Phases 1 to 3 work.

- [ ] Choose Open-Meteo or WeatherAPI
- [ ] Add the internet permission to `android/app/src/main/AndroidManifest.xml` (needed for the release APK)
- [ ] Show current weather on Beranda
- [ ] Show weather per district on Monitoring
- [ ] Replace the sample history in Riwayat
- [ ] Show loading and error messages

## Phase 5: Android build (15%)

- [ ] Set app name, launcher icon and version (`1.0.0+1`)
- [ ] Confirm Application ID is `fishkannone3.bandung_weather`
- [ ] `flutter build apk --debug`
- [ ] `flutter build apk --release`
- [ ] `flutter build appbundle --release`
- [ ] Test the release APK on a real Android phone

## Phase 6: Documentation and submission (5%)

### Play Store draft

- [ ] App name, short description and category
- [ ] Icon, 512 × 512 px
- [ ] At least 4 screenshots
- [ ] Feature graphic, 1024 × 500 px (optional)

### PDF report

- [ ] Cover: app name, Smart City field, class, names and NIM
- [ ] Introduction, design and implementation
- [ ] Testing table and build comparison table
- [ ] Member contributions and conclusion
- [ ] Links to source code, builds and videos
- [ ] File name: `PemrogramanMobile_Kelas_Kelompok_BandungWeather.pdf`

### Files and video

- [ ] Source code ZIP (no `build`, `.dart_tool`, keystore or passwords)
- [ ] Upload APKs, AAB and publication assets to Google Drive
- [ ] Demo video, 5 to 10 minutes, with all members speaking
- [ ] Check that the lecturer can open every link

## Every week

- [ ] Upload a progress video to e-learning: progress, short demo, each member's work, problems and next target

## Optional extras

- [ ] Real phone notifications
- [ ] Dark mode
- [ ] Search or filter
