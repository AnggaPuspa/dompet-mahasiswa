import 'package:flutter/services.dart';

// Satu pintu format rupiah. Halaman tidak merangkai "Rp" sendiri.
// Nilai negatif selalu "-Rp 1.000", bukan "Rp -1.000".
String formatRupiah(num nilai) {
  final negatif = nilai < 0;
  final teks = 'Rp ${_titikRibuan(nilai.abs().round())}';
  return negatif ? '-$teks' : teks;
}

String _titikRibuan(int nilai) {
  final sumber = nilai.toString();
  final hasil = StringBuffer();
  for (var i = 0; i < sumber.length; i++) {
    final sisa = sumber.length - i;
    if (i > 0 && sisa % 3 == 0) {
      hasil.write('.');
    }
    hasil.write(sumber[i]);
  }
  return hasil.toString();
}

/// Mengurai teks tampilan atau angka polos menjadi rupiah utuh (integer).
int? parseRupiah(String teks) {
  final trimmed = teks.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  if (RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
    return int.tryParse(trimmed);
  }
  if (trimmed.startsWith('-')) {
    return null;
  }
  final normalized = trimmed
      .replaceAll('Rp', '')
      .replaceAll('.', '')
      .replaceAll(' ', '')
      .trim();
  if (normalized.isEmpty || !RegExp(r'^[0-9]+$').hasMatch(normalized)) {
    return null;
  }
  return int.tryParse(normalized);
}

/// Memformat input jumlah sebagai `Rp 1.000` saat mengetik.
final List<TextInputFormatter> rupiahInputFormatters = [
  _RupiahInputFormatter(),
];

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final digits = baru.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final amount = int.tryParse(digits);
    if (amount == null) {
      return lama;
    }
    final formatted = formatRupiah(amount);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
