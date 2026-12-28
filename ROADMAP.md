# Status BandungWeather

## Android dan Chrome

Versi ini menyertakan dukungan SQLite WebAssembly, IndexedDB, serta konfigurasi F5 di VS Code. Lihat README.md. Berkas Android, bukti build, gambar laporan dan checksum di docs berasal dari versi pengumpulan Android sebelumnya. Tidak ada APK atau AAB baru dalam paket sumber ini.

## Implementasi proyek

| Komponen | Status | Pemeriksaan lanjutan |
| --- | --- | --- |
| Splash, UI dan navigasi | Implementasi selesai. Enam tampilan dirender dari widget. | Periksa ukuran layar dan font ponsel. |
| Form dan umpan balik | Pengujian widget berhasil untuk validasi, DatePicker, simpan, ubah, batal dan hapus. | Rekam SnackBar dan AlertDialog dalam demonstrasi. |
| CRUD SQLite | Pengujian berkas SQLite berhasil, termasuk penutupan dan pembukaan ulang. | Ulangi pada APK Release setelah aplikasi ditutup. |
| GPS | Izin Android, pemilihan manual dan 30 titik acuan tersedia. | Periksa GPS mati, izin ditolak, serta lokasi di dalam dan luar kota. Batas wilayah masih berupa perkiraan. |
| Cuaca | Open-Meteo untuk data utama, BMKG untuk perbandingan dan WeatherAPI opsional. | WeatherAPI memerlukan kunci pribadi. Pengujian sumber ini memakai respons simulasi. |
| Pencarian, riwayat, tema | Diimplementasikan. Preferensi tema, riwayat dan daftar pantauan disimpan lokal. | Periksa kembali di perangkat. |
| Pemberitahuan | Notifikasi lokal, izin Android, pemeriksaan berkala dan tombol uji tersedia. | Periksa pesan uji dan pengiriman latar belakang di ponsel. |
| Paket Android | APK Debug, APK Release dan AAB berhasil dibuat. | Pengujian ponsel menjadi tanggung jawab kelompok sebelum pengumpulan. |
| Dokumentasi | Ikon, pratinjau, draf laporan dan panduan demonstrasi disediakan. | Lengkapi identitas, bukti pengujian, kontribusi serta tautan aktual. |

## Berkas kelompok

1. Buka docs/DEMO.md dan docs/laporan.html dari proyek yang telah diekstrak.
2. Uji APK Release pada ponsel. Periksa penyimpanan setelah aplikasi ditutup dan dibuka kembali. Jangan mencopot aplikasi di antara kedua pemeriksaan.
3. Rekam demo akhir bersama semua anggota. Lengkapi rekap video mingguan yang sudah diunggah ke LMS.
4. Unggah ZIP sumber, APK Debug, APK Release, AAB, ikon, dan gambar antarmuka ke folder Drive kelompok. Jangan menyertakan kunci API atau keystore.
5. Ekspor laporan lengkap ke PDF, lalu periksa tautan dan hak akses dosen.
