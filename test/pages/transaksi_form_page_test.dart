import 'package:dompet_mahasiswa/pages/transaksi_form_page.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('form memvalidasi pilihan, jumlah, dan panjang catatan', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TransaksiFormPage()));
    final save = find.text(AppStrings.simpanTransaksi);
    final amount = find.descendant(
      of: find.widgetWithText(AppTextField, AppStrings.jumlahRupiah),
      matching: find.byType(TextFormField),
    );
    final note = find.descendant(
      of: find.widgetWithText(AppTextField, AppStrings.catatan),
      matching: find.byType(TextFormField),
    );

    await tester.tap(save);
    await tester.pump();
    expect(find.text(AppStrings.dompetWajib), findsOneWidget);
    expect(find.text(AppStrings.kategoriWajib), findsOneWidget);
    expect(find.text(AppStrings.jumlahWajib), findsOneWidget);

    for (final (input, message) in [
      ('abc', AppStrings.jumlahHarusAngka),
      ('1,5', AppStrings.jumlahHarusAngka),
      ('0', AppStrings.jumlahHarusLebihDari0),
      ('-1', AppStrings.jumlahHarusLebihDari0),
    ]) {
      await tester.enterText(amount, input);
      await tester.tap(save);
      await tester.pump();
      expect(find.text(message), findsOneWidget);
    }

    await tester.enterText(amount, '25000');
    await tester.ensureVisible(note);
    await tester.enterText(note, 'a' * 201);
    await tester.tap(save);
    await tester.pump();
    expect(find.text(AppStrings.catatanMax200), findsOneWidget);
    await tester.enterText(note, 'a' * 200);
    await tester.pump();
    expect(find.text(AppStrings.catatanMax200), findsNothing);
  });
}
