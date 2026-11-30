import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('label dashboard memakai titik tengah', () {
    final budget = AppStrings.budgetTerpakaiBulan('Nov 2026');
    final nominal = AppStrings.nominalBulanIni('Rp 1.000');

    expect(budget.contains('·'), isTrue);
    expect(nominal.contains('·'), isTrue);
    expect(budget.contains('\u00C3'), isFalse);
    expect(nominal.contains('\u00C3'), isFalse);
    expect(budget, '${AppStrings.budgetTerpakai} · Nov 2026');
    expect(nominal, 'Rp 1.000 · ${AppStrings.bulanIni}');
  });
}
