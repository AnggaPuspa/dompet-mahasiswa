import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/entities/transaksi.dart';
import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/utils/date_format.dart';

// Hanya dijalankan bila belum ada dompet.
// Hot restart membuka main lagi; tanpa cek ini data contoh bertambah terus.
Future<void> isiDataContohJikaKosong() async {
  final db = DatabaseHelper.instance;
  if ((await db.getAllDompet()).isNotEmpty) {
    return;
  }

  final utama = await db.insertDompet(const Dompet(nama: 'Dompet Utama'));
  final tabungan = await db.insertDompet(const Dompet(nama: 'Tabungan Kos'));

  final uangSaku = await db.insertKategori(
    Kategori(nama: 'Uang Saku', jenis: JenisKategori.pemasukan.value),
  );
  final beasiswa = await db.insertKategori(
    Kategori(nama: 'Beasiswa', jenis: JenisKategori.pemasukan.value),
  );
  final makan = await db.insertKategori(
    Kategori(nama: 'Makan & Minum', jenis: JenisKategori.pengeluaran.value),
  );
  final transport = await db.insertKategori(
    Kategori(nama: 'Transportasi', jenis: JenisKategori.pengeluaran.value),
  );
  final kuota = await db.insertKategori(
    Kategori(nama: 'Kuota & Pulsa', jenis: JenisKategori.pengeluaran.value),
  );

  final hariIni = DateTime.now();
  Future<void> catat({
    required int dompetId,
    required int kategoriId,
    required int jumlah,
    required int hariLalu,
    String? catatan,
  }) {
    return db.insertTransaksi(
      Transaksi(
        dompetId: dompetId,
        kategoriId: kategoriId,
        jumlah: jumlah,
        tanggal: toIsoDate(hariIni.subtract(Duration(days: hariLalu))),
        catatan: catatan,
      ),
    );
  }

  await catat(
    dompetId: utama,
    kategoriId: uangSaku,
    jumlah: 1500000,
    hariLalu: 2,
    catatan: 'Kiriman orang tua',
  );
  await catat(
    dompetId: tabungan,
    kategoriId: beasiswa,
    jumlah: 2000000,
    hariLalu: 10,
    catatan: 'Beasiswa semester ini',
  );
  await catat(
    dompetId: utama,
    kategoriId: makan,
    jumlah: 45000,
    hariLalu: 1,
    catatan: 'Makan siang kantin',
  );
  await catat(
    dompetId: utama,
    kategoriId: makan,
    jumlah: 28000,
    hariLalu: 0,
    catatan: 'Kopi dan roti',
  );
  await catat(
    dompetId: utama,
    kategoriId: transport,
    jumlah: 15000,
    hariLalu: 1,
    catatan: 'Ojek ke kampus',
  );
  await catat(
    dompetId: utama,
    kategoriId: kuota,
    jumlah: 25000,
    hariLalu: 4,
    catatan: 'Pulsa e-wallet',
  );
  await catat(
    dompetId: utama,
    kategoriId: kuota,
    jumlah: 50000,
    hariLalu: 6,
    catatan: 'Paket internet',
  );
}
