import 'package:characters/characters.dart';

enum KesalahanNamaDompet { kosong, terlaluPendek, terlaluPanjang }

abstract final class NamaDompet {
  static const panjangMinimum = 2;
  static const panjangMaksimum = 40;

  static KesalahanNamaDompet? validasi(String nama) {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) return KesalahanNamaDompet.kosong;
    final panjang = namaBersih.characters.length;
    if (panjang < panjangMinimum) return KesalahanNamaDompet.terlaluPendek;
    if (panjang > panjangMaksimum) return KesalahanNamaDompet.terlaluPanjang;
    return null;
  }
}
