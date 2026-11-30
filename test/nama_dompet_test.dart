import 'package:dompet_mahasiswa/domain/value_objects/nama_dompet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('nama kosong atau hanya spasi ditolak', () {
    for (final nama in ['', '  ', ' \t\n ']) {
      expect(NamaDompet.validasi(nama), KesalahanNamaDompet.kosong);
    }
  });

  test('panjang nama dicek setelah trim dengan batas inklusif 2–40', () {
    expect(NamaDompet.validasi(' A '), KesalahanNamaDompet.terlaluPendek);
    expect(NamaDompet.validasi(' AB '), isNull);
    expect(NamaDompet.validasi('  ${'x' * 40}  '), isNull);
    expect(NamaDompet.validasi('x' * 41), KesalahanNamaDompet.terlaluPanjang);
  });

  test('emoji keluarga dihitung sebagai satu karakter', () {
    const keluarga = '👨‍👩‍👧‍👦';
    expect(NamaDompet.validasi(keluarga), KesalahanNamaDompet.terlaluPendek);
    expect(NamaDompet.validasi('${keluarga}A'), isNull);
  });

  test('panjang nama dompet dihitung per karakter', () {
    // e + aksen gabung adalah satu karakter dan dua rune.
    const grafem = 'e\u0301';
    expect(grafem.runes.length, 2);
    expect(NamaDompet.validasi(grafem), KesalahanNamaDompet.terlaluPendek);
    expect(NamaDompet.validasi(grafem * 2), isNull);
    expect(NamaDompet.validasi(grafem * 40), isNull);
    expect(
      NamaDompet.validasi(grafem * 41),
      KesalahanNamaDompet.terlaluPanjang,
    );
  });
}
