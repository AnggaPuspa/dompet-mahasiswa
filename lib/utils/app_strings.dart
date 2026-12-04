// Semua teks yang pengguna lihat ada di sini.
// Halaman tidak menulis kalimat sendiri, supaya kata yang sama tidak tersebar.
abstract final class AppStrings {
  static const String dompetTidakDitemukan = 'Dompet tidak ditemukan.';
  static const String gagalMemuatFormDompet = 'Gagal memuat form dompet.';
  static const String gagalMenyimpanDompet = 'Gagal menyimpan dompet.';
  static String konfirmasiHapusDompet(String nama) =>
      'Dompet "$nama" akan dihapus. Lanjutkan?';
  static const String belumAdaDompetPesan =
      'Tambah dompet dulu, misalnya Tunai, Bank, atau E-wallet.';
  static const String gagalMenghapusDompet = 'Gagal menghapus dompet.';
  static const String appName = 'Dompet Mahasiswa';
  static const String splashRingkas =
      'Atur keuangan kuliahmu. Catat uang masuk dan keluar, dan pantau saldo semua dompetmu.';
  static const String mulaiSekarang = 'Mulai Sekarang';
  static const String placeholderBody = 'Dompet Mahasiswa';

  static const String dashboard = 'Dashboard';
  static const String riwayat = 'Riwayat';
  static const String riwayatTransaksi = 'Riwayat Transaksi';
  static const String lihatRiwayat = 'Lihat Riwayat';
  static const String hariIni = 'Hari ini';
  static const String transaksi = 'Transaksi';
  static const String dompet = 'Dompet';
  static const String kategori = 'Kategori';
  static const String tambahDompet = 'Tambah Dompet';
  static const String tambahDompetAksi = '+ Tambah Dompet';
  static const String ubahDompet = 'Ubah Dompet';
  static const String tambahKategori = 'Tambah Kategori';
  static const String tambahKategoriAksi = '+ Tambah Kategori';
  static const String kembali = 'Kembali';
  static const String ubahKategori = 'Ubah Kategori';
  static const String tambahTransaksi = 'Tambah Transaksi';
  static const String simpanTransaksi = 'Simpan Transaksi';
  static const String ubahTransaksi = 'Ubah Transaksi';
  static const String simpan = 'Simpan';
  static const String simpanPerubahan = 'Simpan Perubahan';
  static const String batal = 'Batal';
  static const String hapus = 'Hapus';
  static const String ubah = 'Ubah';
  static const String cobaLagi = 'Coba Lagi';
  static const String tambah = 'Tambah';
  static const String ok = 'OK';
  static const String tutup = 'Tutup';
  static const String mengerti = 'Mengerti';

  static const String namaDompet = 'Nama Dompet';
  static const String saldoSaatIni = 'Saldo saat ini · dihitung otomatis';
  static const String hintNamaDompet = 'Contoh: Tunai, Bank, E-wallet';
  static const String namaKategori = 'Nama Kategori';
  static const String hintNamaKategori = 'Contoh: Makan & Minum';
  static const String jenis = 'Jenis';
  static const String jenisKategori = 'Jenis Kategori';
  static const String pemasukan = 'Pemasukan';
  static const String pengeluaran = 'Pengeluaran';
  static const String jumlah = 'Jumlah';
  static const String jumlahRupiah = 'Jumlah (Rp)';
  static const String hintJumlahTransaksi = 'Contoh: 25000';
  static const String hintJumlah = 'Masukkan nominal';
  static const String tanggal = 'Tanggal';
  static const String catatan = 'Catatan';
  static const String hintCatatan = 'Opsional';
  static const String filterBulan = 'Filter Bulan';
  static const String filterKategori = 'Filter Kategori';
  static const String semuaBulan = 'Semua Bulan';
  static const String semua = 'Semua';
  static const String semuaKategori = 'Semua Kategori';
  static const String semuaDompet = 'Semua Dompet';
  static const String pilihDompet = 'Pilih Dompet';
  static const String pilihKategori = 'Pilih Kategori';

  static const String namaDompetWajib = 'Nama dompet wajib diisi';
  static const String namaDompetMin2 = 'Nama dompet minimal 2 karakter';
  static const String namaDompetMax40 = 'Nama dompet maksimal 40 karakter';
  static const String namaKategoriWajib = 'Nama kategori wajib diisi';
  static const String namaKategoriMin2 = 'Nama kategori minimal 2 karakter';
  static const String namaKategoriMax40 = 'Nama kategori maksimal 40 karakter';
  static const String jenisWajib = 'Jenis wajib dipilih';
  static const String jenisKategoriWajib =
      'Pilih jenis kategori: Pemasukan atau Pengeluaran';
  static const String dompetWajib = 'Dompet wajib dipilih';
  static const String kategoriWajib = 'Kategori wajib dipilih';
  static const String jumlahWajib = 'Jumlah wajib diisi';
  static const String jumlahHarusAngka = 'Jumlah harus berupa angka';
  static const String jumlahHarusLebihDari0 = 'Jumlah harus lebih dari 0';
  static const String tanggalWajib = 'Tanggal wajib dipilih';
  static const String catatanMax200 = 'Catatan maksimal 200 karakter';

  static const String saldoTidakCukupPrefix = 'Saldo tidak cukup. Tersedia ';
  static const String dompetTidakBisaDihapusJudul = 'Dompet tidak bisa dihapus';
  static const String dompetTidakBisaDihapus =
      'Dompet tidak bisa dihapus karena masih dipakai transaksi.';
  static const String kategoriTidakBisaDihapusJudul =
      'Kategori tidak bisa dihapus';
  static const String kategoriTidakBisaDihapus =
      'Kategori tidak bisa dihapus karena masih dipakai transaksi.';
  static const String hapusDompetJudul = 'Hapus Dompet?';
  static const String hapusDompetPesan =
      'Dompet ini akan dihapus permanen dari aplikasi.';
  static const String hapusKategoriJudul = 'Hapus Kategori?';
  static const String hapusKategoriPesan =
      'Kategori ini akan dihapus permanen dari aplikasi.';
  static const String hapusTransaksiJudul = 'Hapus transaksi?';
  static const String hapusTransaksiPesan =
      'Transaksi ini akan dihapus. Lanjutkan?';

  static String saldoTidakCukup(String saldoTerformat) =>
      '$saldoTidakCukupPrefix$saldoTerformat';

  static const String belumAdaData = 'Belum ada data';
  static const String belumAdaDompet = 'Belum ada dompet';
  static const String belumAdaKategori = 'Belum ada kategori';
  static const String pesanKategoriKosong =
      'Buat kategori Pemasukan dan Pengeluaran dulu, contohnya Uang Saku atau Makan & Minum.';
  static const String kategoriFilterKosong =
      'Belum ada kategori untuk jenis ini';
  static const String gagalMenghapusKategori = 'Gagal menghapus kategori.';
  static const String gagalMenyimpanKategori = 'Gagal menyimpan kategori.';
  static const String kategoriTidakDitemukan = 'Kategori tidak ditemukan.';
  static String konfirmasiHapusKategori(String nama) =>
      'Kategori "$nama" akan dihapus. Lanjutkan?';

  static const String belumAdaTransaksi = 'Belum ada transaksi';
  static const String pesanBelumAdaTransaksi =
      'Catat pemasukan atau pengeluaran untuk melihat riwayat di sini.';
  static const String tidakAdaTransaksi = 'Tidak ada transaksi';
  static const String tidakAdaTransaksiFilter =
      'Tidak ada transaksi untuk filter bulan atau kategori ini. Coba ubah filter.';
  static const String belumAdaPengeluaranBulanIni =
      'Belum ada pengeluaran bulan ini';
  static const String belumBisaCatatTransaksi = 'Belum bisa mencatat transaksi';
  static const String prasyaratCatatTransaksi =
      'Tambah minimal 1 dompet dan 1 kategori lebih dulu.';
  static const String gagalMemuatDashboard = 'Gagal memuat dashboard';
  static const String gagalMemuatDompet = 'Gagal memuat daftar dompet';
  static const String gagalMemuatKategori = 'Gagal memuat daftar kategori';
  static const String gagalMemuatRiwayat = 'Gagal memuat riwayat.';
  static const String gagalMenghapusTransaksi = 'Gagal menghapus transaksi.';
  static const String gagalMemuatFormTransaksi = 'Gagal memuat form transaksi.';
  static const String dompetDisimpan = 'Dompet berhasil disimpan';
  static const String dompetDiperbarui = 'Dompet berhasil diperbarui';
  static const String dompetDihapus = 'Dompet berhasil dihapus';
  static const String kategoriDisimpan = 'Kategori berhasil disimpan';
  static const String kategoriDiperbarui = 'Kategori berhasil diperbarui';
  static const String kategoriDihapus = 'Kategori berhasil dihapus';
  static const String gagalMenyimpanTransaksi = 'Gagal menyimpan transaksi.';
  static String saldoDompetTidakCukup(String saldo) =>
      'Saldo dompet tidak cukup. Saldo tersedia: $saldo.';
  static String opsiKategoriTransaksi(String nama, String jenis) =>
      '$nama · $jenis';
  static const String transaksiDisimpan = 'Transaksi disimpan.';
  static const String transaksiDiperbarui = 'Transaksi diperbarui.';
  static const String transaksiDihapus = 'Transaksi dihapus.';

  static const String totalSaldo = 'Total Saldo';
  static const String pemasukanBulanIni = 'Pemasukan Bulan Ini';
  static const String pengeluaranBulanIni = 'Pengeluaran Bulan Ini';
  static const String pengeluaranTerbesarBulanIni = 'Pengeluaran Terbesar';

  // Header dashboard mengikuti frame Figma. Belum ada akun di database,
  // jadi sapaan ini tetap, bukan nama yang dibaca dari transaksi.
  static const String sapaan = 'Hello!';
  static const String namaTampilan = 'Angga Puspa';
  static const String inisialTampilan = 'AP';
  static const String budgetTerpakai = 'Budget terpakai';
  static const String dompetSaya = 'Dompet Saya';
  static const String totalSaldoSemuaDompet = 'Total saldo semua dompet';
  static String dompetAktif(int jumlah) => '$jumlah dompet aktif';
  static const String total = 'Total';
  static const String bulanIni = 'bulan ini';
  static const String halamanBelumSiap = 'Halaman ini belum tersedia.';
  static const String pesanDashboardKosong =
      'Tambah dompet dan transaksi untuk melihat ringkasan bulan ini.';

  static String budgetTerpakaiBulan(String bulan) => '$budgetTerpakai · $bulan';

  static String labelNominal(String label, String nominal) => '$label $nominal';

  /// Label pendek di kartu budget. Kata panjang menutup angka.
  static const String masuk = 'Masuk';
  static const String keluar = 'Keluar';

  static String totalNominal(String nominal) => '$total $nominal';

  static String nominalBulanIni(String nominal) => '$nominal · $bulanIni';

  static String jumlahTransaksiDompet(int jumlah) => '$jumlah transaksi';

  static String saldoDanTransaksi(String nominal, int jumlah) =>
      '$nominal · ${jumlahTransaksiDompet(jumlah)}';

  static const String periodeBulanan = 'Bulanan';
  static const String periodeMingguan = 'Mingguan';
  static const String periodeTahunan = 'Tahunan';
  static const String pilihPeriode = 'Pilih Periode';

  /// Singkatan jumlah transaksi di kartu periode, sama dengan frame Figma ("9 trx").
  static const String transaksiSingkat = 'trx';

  static String jumlahTransaksi(int jumlah) => '$jumlah $transaksiSingkat';

  static String tanggalHariIni(String tanggal) => '$hariIni, $tanggal';

  static String dompetDanCatatan(String dompet, String? catatan) {
    final isi = catatan?.trim();
    if (isi == null || isi.isEmpty) {
      return dompet;
    }
    return '$dompet · $isi';
  }
}
