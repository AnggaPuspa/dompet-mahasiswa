import 'dart:async';
import 'dart:io';

import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/pages/dompet_form_page.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/widgets/app_back_button.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:dompet_mahasiswa/widgets/app_notification_button.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/sqlite_setup.dart';

void main() {
  late Directory directory;
  late bool? hasil;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    silenceDatabaseLockWarning();
  });

  setUp(() async {
    hasil = null;
    directory = await Directory.systemTemp.createTemp('dompet_form_');
    DatabaseHelper.pathResolver = () async => join(directory.path, 'test.db');
    await DatabaseHelper.reset();
    await DatabaseHelper.instance.getAllDompet();
  });

  tearDown(() async {
    await DatabaseHelper.reset();
    DatabaseHelper.pathResolver = DatabaseHelper.lokasiBawaan;
    await directory.delete(recursive: true);
  });

  Future<void> buka(WidgetTester tester, {int? id}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                hasil = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => DompetFormPage(id: id)),
                );
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pump();
  }

  final field = find.byType(TextFormField);
  final simpan = find.text(AppStrings.simpan);

  testWidgets('layout tambah menempatkan field di atas dan Simpan di bawah', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await buka(tester);
    await _tunggu(tester, field);
    final header = find.widgetWithText(AppPageHeader, AppStrings.tambahDompet);
    expect(header, findsOneWidget);
    expect(find.byType(AppNotificationButton), findsOneWidget);
    expect(find.text('Contoh: Tunai, Bank, E-wallet'), findsOneWidget);
    expect(
      tester.getTopLeft(field).dy,
      greaterThan(tester.getBottomLeft(header).dy),
    );
    final tombolSimpan = find.widgetWithText(AppButton, AppStrings.simpan);
    expect(tester.getBottomLeft(tombolSimpan).dy, greaterThan(750));
    final posisiSimpan = tester.getTopLeft(tombolSimpan).dy;

    await tester.tap(simpan);
    await tester.pumpAndSettle();
    final error = find.text(AppStrings.namaDompetWajib);
    expect(error, findsOneWidget);
    expect(
      tester.getTopLeft(error).dy,
      greaterThan(tester.getBottomLeft(field).dy),
    );
    expect(tester.getTopLeft(tombolSimpan).dy, posisiSimpan);
    expect(tester.takeException(), isNull);
  });

  testWidgets('validasi menghitung emoji gabungan sebagai satu karakter', (
    tester,
  ) async {
    await buka(tester);
    await _tunggu(tester, field);
    expect(find.bySemanticsIdentifier('dompet_nama'), findsOneWidget);
    expect(find.byType(AppBackButton), findsOneWidget);

    await tester.enterText(field, '👨‍👩‍👧‍👦');
    await tester.tap(simpan);
    await tester.pump();

    expect(find.text(AppStrings.namaDompetMin2), findsOneWidget);
    expect(hasil, isNull);
    final dompet = await tester.runAsync(DatabaseHelper.instance.getAllDompet);
    expect(dompet, isEmpty);
  });

  testWidgets('tambah menyimpan nama trim dan mengembalikan true', (
    tester,
  ) async {
    await buka(tester);
    await _tunggu(tester, field);
    await tester.enterText(field, '  Tunai  ');
    await tester.tap(simpan);
    await _tunggu(tester, find.text(AppStrings.dompetDisimpan));

    expect(hasil, isTrue);
    final dompet = await tester.runAsync(DatabaseHelper.instance.getAllDompet);
    expect(dompet?.single.nama, 'Tunai');
  });

  testWidgets('ubah memuat nama lama dan menyimpan nama baru', (tester) async {
    final id = await tester.runAsync(
      () => DatabaseHelper.instance.insertDompet(const Dompet(nama: 'Tunai')),
    );
    expect(id, isNotNull);
    await buka(tester, id: id);
    await _tunggu(tester, field);
    final nama = find.descendant(
      of: find.bySemanticsIdentifier('dompet_nama'),
      matching: find.byType(TextFormField),
    );
    expect(tester.widget<TextFormField>(nama).controller?.text, 'Tunai');
    expect(find.text(AppStrings.saldoSaatIni), findsOneWidget);
    expect(find.text(formatRupiah(0)), findsOneWidget);
    expect(find.text(AppStrings.simpanPerubahan), findsOneWidget);
    expect(find.text(AppStrings.simpan), findsNothing);
    await tester.enterText(nama, 'Bank');
    await tester.tap(find.text(AppStrings.simpanPerubahan));
    await _tunggu(tester, find.text(AppStrings.dompetDiperbarui));

    expect(hasil, isTrue);
    final dompet = await tester.runAsync(
      () => DatabaseHelper.instance.getDompetById(id!),
    );
    expect(dompet?.nama, 'Bank');
  });

  testWidgets('kembali ditahan saat simpan dan error tetap di form', (
    tester,
  ) async {
    await tester.runAsync(DatabaseHelper.reset);
    final lokasi = Completer<String>();
    DatabaseHelper.pathResolver = () => lokasi.future;
    await buka(tester);
    await _tunggu(tester, field);
    await tester.enterText(field, 'Tunai');
    await tester.tap(simpan);
    await tester.pump();

    final scope = tester.widget<PopScope<bool>>(find.byType(PopScope<bool>));
    expect(scope.canPop, isFalse);
    expect(
      tester.widget<AppBackButton>(find.byType(AppBackButton)).enabled,
      isFalse,
    );
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(field, findsOneWidget);

    lokasi.completeError(StateError('Gagal buka DB'));
    await _tunggu(tester, find.text(AppStrings.gagalMenyimpanDompet));
    expect(field, findsOneWidget);
    expect(hasil, isNull);
    expect(
      tester.widget<AppBackButton>(find.byType(AppBackButton)).enabled,
      isTrue,
    );
  });

  testWidgets('ID yang tidak ada menampilkan pesan tidak ditemukan', (
    tester,
  ) async {
    await buka(tester, id: 999);
    await _tunggu(tester, find.text(AppStrings.dompetTidakDitemukan));
    expect(find.text(AppStrings.gagalMemuatFormDompet), findsNothing);
    expect(hasil, isNull);
  });

  testWidgets('error query menampilkan pesan gagal memuat', (tester) async {
    await tester.runAsync(DatabaseHelper.reset);
    DatabaseHelper.pathResolver = () async => throw StateError('Gagal buka DB');
    await buka(tester, id: 1);
    await _tunggu(tester, find.text(AppStrings.gagalMemuatFormDompet));
    expect(find.text(AppStrings.dompetTidakDitemukan), findsNothing);
    expect(hasil, isNull);
  });
}

Future<void> _tunggu(WidgetTester tester, Finder finder) async {
  for (var percobaan = 0; percobaan < 100; percobaan++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 30));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 350));
      return;
    }
  }
  expect(finder, findsOneWidget);
}
