import 'package:dompet_mahasiswa/domain/value_objects/nama_dompet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
