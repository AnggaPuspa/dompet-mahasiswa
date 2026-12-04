import 'dart:async';
import 'dart:io';

import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/entities/transaksi.dart';
import 'package:dompet_mahasiswa/pages/dompet_list_page.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/widgets/app_card.dart';
import 'package:dompet_mahasiswa/widgets/summary_card.dart';
import 'package:dompet_mahasiswa/widgets/icon_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/sqlite_setup.dart';

void main() {
  late Directory storage;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    silenceDatabaseLockWarning();
  });

  setUp(() async {
    storage = await Directory.systemTemp.createTemp('dompet_flow_');
    DatabaseHelper.pathResolver = () async => join(storage.path, 'dompet.db');
    await DatabaseHelper.reset();
    await DatabaseHelper.instance.getAllDompet();
  });

  tearDown(() async {
    await DatabaseHelper.reset();
    DatabaseHelper.pathResolver = DatabaseHelper.lokasiBawaan;
    await storage.delete(recursive: true);
  });

  testWidgets('layout daftar Dompet menampilkan kartu dan membuka ID nyata', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.runAsync(() async {
      final database = DatabaseHelper.instance;
      await database.insertDompet(const Dompet(nama: 'Tunai'));
      await database.insertDompet(const Dompet(nama: 'Bank'));
    });

    await tester.pumpWidget(const MaterialApp(home: DompetListPage()));
    final bank = find.widgetWithText(AppCard, 'Bank');
    await _tungguWidget(tester, bank);

    expect(find.text(AppStrings.dompetSaya), findsOneWidget);
    expect(find.text(AppStrings.totalSaldoSemuaDompet), findsOneWidget);
    expect(find.text(AppStrings.semuaDompet), findsOneWidget);
    expect(find.text(AppStrings.dompetAktif(2)), findsOneWidget);
    expect(find.text(AppStrings.tambahDompetAksi), findsNothing);
    expect(find.byTooltip(AppStrings.tambahDompet), findsOneWidget);
    expect(
      tester.getSize(find.byType(SummaryCard)).width,
      tester.getSize(bank).width,
    );
    expect(find.widgetWithText(AppCard, 'Tunai'), findsOneWidget);
    expect(
      find.descendant(
        of: bank,
        matching: find.text(AppStrings.saldoDanTransaksi(formatRupiah(0), 0)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bank, matching: find.byType(AppIconButton)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(bank);
    final nama = find.descendant(
      of: find.bySemanticsIdentifier('dompet_nama'),
      matching: find.byType(TextFormField),
    );
    await _tungguWidget(tester, nama);
    expect(find.text(AppStrings.ubahDompet), findsOneWidget);
    expect(find.bySemanticsIdentifier('dompet_hapus'), findsOneWidget);
    expect(find.text(AppStrings.saldoSaatIni), findsOneWidget);
    expect(find.text(AppStrings.simpanPerubahan), findsOneWidget);
    expect(tester.widget<TextFormField>(nama).controller?.text, 'Bank');
  });

  testWidgets('tambah, ubah, batal hapus, dan hapus dompet', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DompetListPage()));
    final tambah = find.text(AppStrings.tambahDompet);
    await _tungguWidget(tester, tambah);
    await tester.tap(tambah);
    await tester.pumpAndSettle();

    final simpan = find.text(AppStrings.simpan);
    await tester.tap(simpan);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.namaDompetWajib), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '  Tunai  ');
    await tester.tap(simpan);
    final tunai = find.widgetWithText(AppCard, 'Tunai');
    await _tungguWidget(tester, tunai);
    expect(find.text(formatRupiah(0)), findsOneWidget);

    await tester.tap(tunai);
    final field = find.descendant(
      of: find.bySemanticsIdentifier('dompet_nama'),
      matching: find.byType(TextFormField),
    );
    await _tungguWidget(tester, field);
    expect(tester.widget<TextFormField>(field).controller?.text, 'Tunai');
    expect(find.text(AppStrings.simpanPerubahan), findsOneWidget);
    await tester.enterText(field, 'Kartu');
    await tester.tap(find.text(AppStrings.simpanPerubahan));
    final kartu = find.widgetWithText(AppCard, 'Kartu');
    await _tungguWidget(tester, kartu);

    await tester.tap(kartu);
    await _tungguWidget(tester, find.text(AppStrings.saldoSaatIni));
    final hapus = find.bySemanticsIdentifier('dompet_hapus');
    expect(
      tester
          .widget<AppIconButton>(
            find.descendant(of: hapus, matching: find.byType(AppIconButton)),
          )
          .variant,
      IconTileVariant.delete,
    );
    await tester.tap(hapus);
    await _tungguWidget(tester, find.text(AppStrings.hapusDompetJudul));
    await tester.tap(find.text(AppStrings.batal));
    await _tungguWidget(tester, find.text(AppStrings.ubahDompet));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await _tungguWidget(tester, kartu);

    await tester.tap(kartu);
    await _tungguWidget(tester, find.text(AppStrings.saldoSaatIni));
    await tester.tap(hapus);
    await _tungguWidget(tester, find.text(AppStrings.hapusDompetJudul));
    await tester.tap(find.text(AppStrings.hapus));
    await _tungguWidget(tester, find.text(AppStrings.belumAdaDompet));
  });

  testWidgets('daftar tetap terlihat selama memuat ulang setelah form', (
    tester,
  ) async {
    await tester.runAsync(
      () => DatabaseHelper.instance.insertDompet(const Dompet(nama: 'Tunai')),
    );
    await tester.pumpWidget(const MaterialApp(home: DompetListPage()));
    final kartu = find.widgetWithText(AppCard, 'Tunai');
    await _tungguWidget(tester, kartu);
    await tester.tap(find.byTooltip(AppStrings.tambahDompet));
    await _tungguWidget(tester, find.byType(TextFormField));

    await tester.runAsync(DatabaseHelper.reset);
    final lokasi = Completer<String>();
    DatabaseHelper.pathResolver = () => lokasi.future;
    tester.state<NavigatorState>(find.byType(Navigator)).pop(true);
    for (var frame = 0; frame < 15; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final kartuTerlihat = kartu.evaluate().isNotEmpty;
    final spinnerTerlihat = find
        .byType(CircularProgressIndicator)
        .evaluate()
        .isNotEmpty;
    lokasi.completeError(StateError('Gagal buka DB'));
    await _tungguWidget(tester, find.text(AppStrings.gagalMemuatDompet));
    expect(kartuTerlihat, isTrue);
    expect(spinnerTerlihat, isFalse);
  });

  testWidgets('gagal memuat daftar bisa dicoba lagi', (tester) async {
    await tester.runAsync(DatabaseHelper.reset);
    DatabaseHelper.pathResolver = () async => throw StateError('Gagal buka DB');
    await tester.pumpWidget(const MaterialApp(home: DompetListPage()));
    await _tungguWidget(tester, find.text(AppStrings.gagalMemuatDompet));

    DatabaseHelper.pathResolver = () async => join(storage.path, 'dompet.db');
    await tester.runAsync(DatabaseHelper.instance.getAllDompet);
    await tester.tap(find.text(AppStrings.cobaLagi));
    await _tungguWidget(tester, find.text(AppStrings.belumAdaDompet));
  });

  testWidgets('saldo ditampilkan dan dompet terpakai tidak dihapus', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = DatabaseHelper.instance;
      final dompetId = await db.insertDompet(const Dompet(nama: 'Bank'));
      final kategoriId = await db.insertKategori(
        Kategori(nama: 'Gaji', jenis: 'Pemasukan'),
      );
      await db.insertTransaksi(
        Transaksi(
          dompetId: dompetId,
          kategoriId: kategoriId,
          jumlah: 50000,
          tanggal: '2026-11-25',
        ),
      );
    });

    await tester.pumpWidget(const MaterialApp(home: DompetListPage()));
    final bank = find.widgetWithText(AppCard, 'Bank');
    await _tungguWidget(tester, find.text(formatRupiah(50000)));
    await tester.tap(bank);
    await _tungguWidget(tester, find.text(AppStrings.saldoSaatIni));
    await tester.tap(find.bySemanticsIdentifier('dompet_hapus'));
    await _tungguWidget(tester, find.text(AppStrings.hapusDompetJudul));
    await tester.tap(find.text(AppStrings.hapus));
    await _tungguWidget(
      tester,
      find.text(AppStrings.dompetTidakBisaDihapusJudul),
    );
    expect(find.text(AppStrings.dompetTidakBisaDihapus), findsOneWidget);
    await tester.tap(find.text(AppStrings.mengerti));
    await _tungguWidget(tester, find.text(AppStrings.ubahDompet));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await _tungguWidget(tester, bank);
  });
}

Future<void> _tungguWidget(WidgetTester tester, Finder finder) async {
  for (var percobaan = 0; percobaan < 300; percobaan++) {
    await tester.pump(const Duration(milliseconds: 16));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 350));
      if (finder.evaluate().isNotEmpty) return;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
  expect(finder, findsOneWidget);
}
