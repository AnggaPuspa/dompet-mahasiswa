import 'dart:io';

import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/pages/transaksi_form_page.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/widgets/app_dropdown_form_field.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/sqlite_setup.dart';

void main() {
  late Directory directory;
  late DatabaseHelper database;
  late int wallet;
  late int income;
  late int expense;
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    silenceDatabaseLockWarning();
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('transaksi_form_');
    DatabaseHelper.pathResolver = () async => '${directory.path}/test.db';
    await DatabaseHelper.reset();
    database = DatabaseHelper.instance;
    wallet = await database.insertDompet(const Dompet(nama: 'Tunai'));
    income = await database.insertKategori(
      Kategori(nama: 'Gaji', jenis: AppStrings.pemasukan),
    );
    expense = await database.insertKategori(
      Kategori(nama: 'Makan', jenis: AppStrings.pengeluaran),
    );
  });
  tearDown(() async {
    await DatabaseHelper.reset();
    DatabaseHelper.pathResolver = DatabaseHelper.lokasiBawaan;
    await directory.delete(recursive: true);
  });

  Future<void> open(WidgetTester tester, {int? id}) async {
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => TransaksiFormPage(id: id)),
            ),
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('Buka'));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> choose(WidgetTester tester, String label, String option) async {
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text(label),
          matching: find.byType(AppDropdownFormField<int>),
        ),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('gagal memuat bisa dicoba lagi', (tester) async {
    await tester.runAsync(DatabaseHelper.reset);
    DatabaseHelper.pathResolver = () async => throw StateError('offline');
    await open(tester);
    expect(find.text(AppStrings.cobaLagi), findsOneWidget);
    expect(find.text(AppStrings.simpanTransaksi), findsNothing);

    DatabaseHelper.pathResolver = () async => '${directory.path}/test.db';
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.cobaLagi));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.simpanTransaksi), findsOneWidget);
    expect(find.text(AppStrings.cobaLagi), findsNothing);
  });

  testWidgets('simpan pemasukan, tolak saldo kurang, dan ubah pengeluaran', (
    tester,
  ) async {
    final amount = find.descendant(
      of: find.widgetWithText(AppTextField, AppStrings.jumlahRupiah),
      matching: find.byType(TextFormField),
    );
    Future<void> save() async {
      await tester.runAsync(() async {
        await tester.tap(find.text(AppStrings.simpanTransaksi));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
    }

    await open(tester);
    await choose(tester, AppStrings.dompet, 'Tunai');
    await choose(
      tester,
      AppStrings.kategori,
      AppStrings.opsiKategoriTransaksi('Gaji', AppStrings.pemasukan),
    );
    await tester.enterText(amount, '10000');
    await save();
    await tester.runAsync(() async {
      expect(await database.getSaldoDompet(wallet), 10000);
      expect((await database.getAllTransaksi()).single.kategoriId, income);
    });

    await open(tester);
    await choose(tester, AppStrings.dompet, 'Tunai');
    await choose(
      tester,
      AppStrings.kategori,
      AppStrings.opsiKategoriTransaksi('Makan', AppStrings.pengeluaran),
    );
    await tester.enterText(amount, '10001');
    await save();
    expect(
      find.text('Saldo dompet tidak cukup. Saldo tersedia: Rp 10.000.'),
      findsOneWidget,
    );
    await tester.runAsync(() async {
      expect((await database.getAllTransaksi()).length, 1);
    });
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(amount, '10000');
    await save();
    final transactionId = await tester.runAsync(() async {
      expect(await database.getSaldoDompet(wallet), 0);
      return (await database.getAllTransaksi())
          .firstWhere((row) => row.kategoriId == expense)
          .id;
    });
    expect(transactionId, isNotNull);

    await open(tester, id: transactionId);
    expect(find.text(AppStrings.ubahTransaksi), findsOneWidget);
    expect(
      tester.widget<TextFormField>(amount).controller?.text,
      formatRupiah(10000),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await save();
    expect(find.text('Buka'), findsOneWidget);
    await tester.runAsync(() async {
      await DatabaseHelper.reset();
      final reopened = DatabaseHelper.instance;
      expect(await reopened.getSaldoDompet(wallet), 0);
      expect((await reopened.getAllTransaksi()).length, 2);
    });
  });

  testWidgets('form memvalidasi pilihan, jumlah, dan panjang catatan', (
    tester,
  ) async {
    await open(tester);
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
      ('abc', AppStrings.jumlahWajib),
      ('0', AppStrings.jumlahHarusLebihDari0),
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
