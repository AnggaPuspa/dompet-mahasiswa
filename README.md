# Dompet Mahasiswa

[![CI](https://github.com/AnggaPuspa/dompet-mahasiswa/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/AnggaPuspa/dompet-mahasiswa/actions/workflows/ci.yml)
[![Flutter 3.47.9](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)](https://github.com/AnggaPuspa/dompet-mahasiswa/blob/main/.github/workflows/ci.yml)
[![APK](https://img.shields.io/badge/APK-GitHub%20Releases-181717?logo=github)](https://github.com/AnggaPuspa/dompet-mahasiswa/releases)

Dompet Mahasiswa adalah aplikasi Android *offline-first* untuk mencatat pemasukan, pengeluaran, dan saldo mahasiswa di banyak dompet. Data tersimpan lokal di perangkat memakai SQLite, tanpa server dan tanpa login. Versi di `pubspec.yaml` adalah `1.0.0+1`.

## Tangkapan layar

Gambar di bawah diambil dari APK rilis `1.0.0+1` (`2de704d`) di emulator Android, dengan data contoh yang terisi saat aplikasi pertama dibuka.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/splash.png" width="180" alt="Splash screen Dompet Mahasiswa dengan maskot dan tombol Mulai Sekarang" /><br />Splash</td>
    <td align="center"><img src="docs/screenshots/dashboard.png" width="180" alt="Dashboard dengan kartu budget, daftar dompet, dan pengeluaran terbesar" /><br />Dashboard</td>
    <td align="center"><img src="docs/screenshots/dompet.png" width="180" alt="Daftar Dompet Saya dengan total saldo semua dompet" /><br />Dompet</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/transaksi.png" width="180" alt="Form Tambah Transaksi dengan field dompet, kategori, jumlah, tanggal, dan catatan" /><br />Form transaksi</td>
    <td align="center"><img src="docs/screenshots/riwayat.png" width="180" alt="Riwayat transaksi dengan filter periode dan kategori" /><br />Riwayat</td>
    <td align="center"><img src="docs/screenshots/kategori.png" width="180" alt="Daftar kategori dengan filter Semua, Pemasukan, dan Pengeluaran" /><br />Kategori</td>
  </tr>
</table>

## Fitur utama

- **Splash.** Animasi Lottie, judul, deskripsi singkat, dan tombol **Mulai Sekarang**. Setelah animasi selesai, layar pindah sendiri ke dashboard.
- **Dashboard.** Kartu budget bulan ini menampilkan rasio pengeluaran terhadap pemasukan, nominal Masuk dan Keluar, serta progress bar. Maskot berubah menurut persentase: dadah saat belum ada data, santai di bawah 50%, waspada 50–80%, panik di atas 80%. Di bawahnya ada daftar **Dompet Saya** yang digeser horizontal, tiga kategori **Pengeluaran Terbesar** bulan ini, dan *pull-to-refresh*.
- **Dompet.** Total saldo seluruh dompet, plus tambah, ubah, dan hapus. Nama 2–40 karakter. Di form ubah, saldo hanya dibaca. Dompet yang masih dipakai transaksi tidak bisa dihapus.
- **Kategori.** Daftar dengan chip **Semua**, **Pemasukan**, dan **Pengeluaran**. Tambah, ubah, dan hapus kategori (nama 2–40 karakter plus jenis). Kategori yang masih dipakai transaksi tidak bisa dihapus.
- **Transaksi.** Tambah, ubah, dan hapus. Form meminta dompet, kategori, nominal lebih dari 0, tanggal lewat *date picker*, dan catatan opsional maksimal 200 karakter. Pengeluaran dicek terhadap saldo dompet; saat edit, saldo lama ikut dihitung.
- **Riwayat.** Daftar transaksi dengan filter periode **Bulanan**, **Mingguan**, atau **Tahunan** (beserta jumlah transaksi) dan filter kategori lewat chip.
- **Data contoh.** Jika database masih kosong saat aplikasi pertama dibuka, terisi 2 dompet (**Dompet Utama**, **Tabungan Kos**), 5 kategori (**Uang Saku**, **Beasiswa**, **Makan & Minum**, **Transportasi**, **Kuota & Pulsa**), dan 7 transaksi dalam 10 hari terakhir.
- **Tampilan.** Nominal Rupiah dan tanggal Indonesia, font Lexend Deca, Lottie di splash dan *empty state*, serta navigasi 5 tab lewat `IndexedStack`. Ikon lonceng di header hanya tampilan.

## Coba langsung

Unduh APK dari [GitHub Releases](https://github.com/AnggaPuspa/dompet-mahasiswa/releases).

Rilis terbaru: **Dompet Mahasiswa 1.0.0+1 (2de704d)**, berkas `dompet-mahasiswa-1.0.0+1-2de704d.apk` (sekitar 54 MiB).

1. Buka halaman rilis di HP Android, lalu unduh berkas APK.
2. Buka berkas unduhan lewat Files atau notifikasi unduhan.
3. Jika diminta, izinkan pemasangan dari sumber tersebut.
4. Ketuk **Pasang**, lalu buka aplikasi.

APK ini ditandatangani dengan *debug keystore* untuk pengujian internal dan QA. Paket ini belum untuk Play Store.

## Menjalankan dari kode sumber

Prasyarat:

- Flutter SDK yang membawa Dart `^3.12.0` ([pasang Flutter](https://docs.flutter.dev/get-started/install), [siapkan Android](https://docs.flutter.dev/platform-integration/android/setup))
- Perangkat Android atau emulator yang terlihat di `flutter devices`

CI memakai Flutter **3.47.9**. Versi itu yang diuji di GitHub Actions.

```bash
git clone https://github.com/AnggaPuspa/dompet-mahasiswa.git
cd dompet-mahasiswa
flutter pub get
flutter run
```

Repo ini hanya menargetkan Android. Folder platform yang ada adalah `android/`.

## Arsitektur dan struktur folder

Layar memakai `StatefulWidget` dan `setState`.

Alur data: UI → `DatabaseHelper` → application → domain → infrastructure / SQLite.

| Layer | Lokasi | Isi |
| --- | --- | --- |
| Presentasi | `lib/pages/`, `lib/widgets/`, `lib/theme/`, `lib/utils/` | Layar, widget bersama, design token, formatter Rupiah dan tanggal, teks UI |
| Pintu akses data | `lib/database/database_helper.dart` | `DatabaseHelper.instance` yang dipanggil layar |
| Application | `lib/application/` | `KelolaDompet`, `KelolaKategori`, `KelolaTransaksi`, `KueriLaporan` |
| Domain | `lib/domain/` | Entity, interface repository, value object (`NamaDompet`, `NamaKategori`, `JenisKategori`), aturan `hitungSaldo` |
| Infrastruktur | `lib/infrastructure/persistence/` | Repository SQLite, skema `AppDatabase`, seed data contoh |

Berkas database: `dompet_mahasiswa.db`. Semua baca dan tulis dari UI lewat `DatabaseHelper`.

## Tech stack dan pengujian

| Bagian | Yang dipakai |
| --- | --- |
| Framework | Flutter SDK, Dart `^3.12.0` |
| Penyimpanan | `sqflite ^2.4.6`, `path_provider ^2.1.6`, `path ^1.9.1` |
| UI dan aset | `flutter_svg ^2.5.1`, `lottie ^3.8.2`, `characters ^1.4.1`, font Lexend Deca |
| Kualitas | `flutter_test`, `sqflite_common_ffi ^2.4.7`, `flutter_lints ^6.0.0` |
| UI end-to-end | Maestro, flow di `.maestro/` |
| CI | GitHub Actions: `ci.yml` (format, analyze, test) dan `build-apk.yml` (build dan rilis APK setiap push ke `main`) |

Dari root repo:

```bash
flutter pub get
flutter analyze
flutter test
```

Satu berkas tes: `flutter test test/database_helper_test.dart`.

CI menjalankan format, `flutter analyze`, dan `flutter test`. Flow Maestro dijalankan terpisah. Pasang CLI, bangun aplikasi, dan arti tiap flow ada di [`.maestro/README.md`](.maestro/README.md). Setelah aplikasi terpasang di emulator atau perangkat:

```bash
maestro test .maestro/
maestro test .maestro/smoke.yaml
```

## Tim dan kontributor

Pembuat utama: [Angga Puspa](https://www.anggapuspa.web.id).

Kontributor repositori: [@AnggaPuspa](https://github.com/AnggaPuspa), [@newivankoic](https://github.com/newivankoic), [@bebiaad](https://github.com/bebiaad).

## Lisensi

Kode ini dirilis di bawah [MIT License](LICENSE).
