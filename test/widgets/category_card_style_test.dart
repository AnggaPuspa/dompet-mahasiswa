import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/widgets/category_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('forCategory mengenali nama singkat dan kata kunci', () {
    expect(
      CategoryCardStyle.forCategory(
        'Transport',
        JenisKategori.pengeluaran.value,
      ).asset,
      AppAssets.kategoriTransport,
    );
    expect(
      CategoryCardStyle.forCategory(
        'Makan',
        JenisKategori.pengeluaran.value,
      ).asset,
      AppAssets.kategoriMakan,
    );
    expect(
      CategoryCardStyle.forCategory(
        'Beasiswa',
        JenisKategori.pemasukan.value,
      ).asset,
      AppAssets.kategoriGaji,
    );
    expect(
      CategoryCardStyle.forCategory(
        'Transportasi',
        JenisKategori.pengeluaran.value,
      ).asset,
      AppAssets.kategoriTransport,
    );
  });
}
