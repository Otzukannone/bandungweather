# BandungWeather

Proyek UAS Pemrograman Mobile Itenas Bandung. Aplikasi Flutter dan Dart untuk Android dengan tema Smart Environment. Nomor versi 1.0.0+1, Application ID `fishkannone3.bandung_weather`.

## Mulai dari sini

1. Ekstrak ZIP, lalu buka direktori yang berisi `pubspec.yaml` di VS Code atau Android Studio. Folder Android sudah tersedia.
2. Siapkan Flutter 3.50.4 stable, JDK 21, Android SDK Platform 37.0, 36 dan 35, Build Tools 36.0.0 serta NDK 28.2.13676358. Pastikan SDK Manager dapat mengunduh komponen yang dibutuhkan. Jalankan `flutter doctor -v`.
3. Hubungkan ponsel Android yang telah mengaktifkan USB debugging atau buka emulator. Jalankan perintah dari direktori proyek.

```sh
flutter pub get
flutter devices
flutter run
```

Untuk mencoba hasil akhir di ponsel, instal APK Release yang disertakan terpisah. Jangan jalankan ulang `flutter create`. Uji penyimpanan dengan menutup dan membuka ulang aplikasi tanpa mencopot instalasinya.

## Cara menggunakan aplikasi

- Beranda menampilkan kondisi dari Open-Meteo. Lokasi awal Kota Bandung menggunakan titik Braga di Kecamatan Sumur Bandung. GPS memilih titik terdekat di antara 30 titik kelurahan. Jika izin ditolak, pilih kecamatan dari kartu biru. Tarik layar ke bawah untuk memperbarui. Ikon bulan atau matahari mengganti tema.
- Monitoring menampilkan empat lokasi awal. Tambah lokasi dengan tombol di bawah daftar. Ketuk kartu untuk membandingkan sumber atau menghapus lokasi dari daftar pantauan. Aturan notifikasi untuk lokasi tersebut tetap berlaku dan dapat dihapus secara terpisah.
- Riwayat berisi hingga 500 pembacaan terakhir. Setiap pasangan lokasi dan waktu hanya disimpan sekali. Kolom pencarian berlaku untuk kedua tab.
- Atur Notifikasi memerlukan nama, lokasi, minimal satu kondisi, tanggal mulai dan durasi. Jika tanggal sudah lewat, durasi yang telah berakhir menghasilkan status Selesai. Aturan mendatang berstatus Terjadwal.
- Ketuk Notifikasi Aktif di Beranda untuk melihat seluruh aturan. Gunakan pensil untuk mengubah, ikon sampah untuk menghapus, atau tombol tambah untuk membuat aturan baru. Ikon lonceng di kanan atas mengirim pesan uji yang diberi label khusus.

## Cuaca dan notifikasi

Open-Meteo menjadi sumber utama. Aplikasi mengambil kondisi beberapa lokasi dalam satu permintaan. Data terakhir tetap terlihat dengan label tersimpan saat permintaan gagal. Aplikasi yang pertama kali dijalankan tanpa internet tetap dapat menyimpan aturan. Prakiraan BMKG dipilih berdasarkan waktu terdekat saat panel perbandingan dibuka. WeatherAPI dapat diaktifkan bila kelompok memiliki kunci sendiri.

```sh
flutter run --dart-define=WEATHER_API_KEY=KUNCI_LOKAL
```

Jangan memasukkan kunci ke repositori atau berkas pengumpulan. Nilai dart-define dapat terbaca dari biner. Gunakan server perantara bila kunci harus dirahasiakan. APK dan AAB tugas ini tidak menyertakan kunci WeatherAPI.

Waktu menggunakan WIB. Hujan dipicu oleh presipitasi ≥ 1 mm pada interval data terkini, suhu tinggi ≥ 32 °C, suhu rendah ≤ 20 °C, atau kecepatan angin ≥ 25 km/jam. Salah satu kondisi yang dipilih sudah cukup. Pembacaan yang berusia satu jam atau lebih diabaikan untuk notifikasi. Pengiriman dibatasi satu kali per aturan setiap dua jam. Perubahan aturan mereset batas tersebut.

Saat aplikasi terbuka, cuaca diperbarui setiap 15 menit dan saat kembali ke aplikasi. WorkManager meminta pemeriksaan latar belakang setiap 30 menit dengan koneksi internet. Waktu eksekusi dapat bergeser karena pengaturan daya Android. Izin notifikasi harus aktif. Aplikasi menggunakan posisi GPS hanya untuk memilih titik acuan di perangkat. Permintaan cuaca menggunakan koordinat titik acuan atau kode kelurahan. Batas kota menggunakan perkiraan persegi panjang dan tidak menentukan batas administratif resmi.

## Struktur

| Berkas | Peran |
| --- | --- |
| lib/controller.dart | Koordinasi UI, penyimpanan dan pembaruan |
| lib/services/storage.dart | SQLite untuk rules, watched, readings dan preferences |
| lib/services/weather_service.dart | Permintaan dan pengolahan tiga sumber |
| lib/services/alerts.dart | Notifikasi Android dan pekerjaan berkala |
| lib/services/location_service.dart | Izin GPS serta pencarian titik terdekat |
| lib/data/locations.dart | Kode adm4 BMKG dan koordinat kelurahan |
| lib/models/ | Data cuaca, rentang tanggal dan kondisi notifikasi |
| lib/screens/ | Splash, Beranda, Monitoring, form, daftar dan perbandingan |
| test/ | Pengujian logika, SQLite dan interaksi widget |
| docs/ | Rancangan laporan, pratinjau antarmuka dan panduan demonstrasi |

## Pemeriksaan dan build

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
```

Build APK tersimpan di `build/app/outputs/flutter-apk/`. AAB tersimpan di `build/app/outputs/bundle/release/`. Gradle menggunakan kunci debug untuk penilaian kelas, termasuk mode release. Untuk pengujian SQLite di komputer, paket pengujian menggunakan SQLite sistem melalui FFI. Pada Linux sediakan libsqlite3.so dan pada Windows gunakan winsqlite3 bawaan. Android menggunakan sqflite. Folder web dari repositori awal tidak menjadi target pengujian.

## Sumber

- [Open-Meteo](https://open-meteo.com/) untuk data cuaca, dengan atribusi [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Satuan dan deskripsi kode cuaca ditampilkan dalam bahasa Indonesia.
- [BMKG](https://www.bmkg.go.id/data/prakiraan-cuaca) untuk prakiraan terbuka, kode kelurahan dan koordinat titik acuan.
- [WeatherAPI](https://www.weatherapi.com/) untuk sumber pembanding opsional.
