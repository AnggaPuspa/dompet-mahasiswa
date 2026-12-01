import 'dart:io';

import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/main.dart';
import 'package:dompet_mahasiswa/pages/main_shell.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/sqlite_setup.dart';

void main() {
  testWidgets('shell berpindah ke lima tujuan dan membuka form dompet', (
    tester,
  ) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    silenceDatabaseLockWarning();
    final directory = Directory.systemTemp.createTempSync('shell_');
    DatabaseHelper.pathResolver = () async {
      return path.join(directory.path, 'test.db');
    };
    await DatabaseHelper.reset();
    addTearDown(() async {
      await DatabaseHelper.reset();
      DatabaseHelper.pathResolver = DatabaseHelper.lokasiBawaan;
      if (directory.existsSync()) {
        directory.deleteSync(recursive: true);
      }
    });
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(() => tester.pumpWidget(const DompetMahasiswaApp()));
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.mulaiSekarang));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });
    await _waitFor(tester, find.text(AppStrings.belumAdaData));

    expect(find.bySemanticsIdentifier('nav_dashboard'), findsOneWidget);
    expect(find.bySemanticsIdentifier('nav_dompet'), findsOneWidget);
    expect(find.bySemanticsIdentifier('nav_transaksi'), findsOneWidget);
    expect(find.bySemanticsIdentifier('nav_riwayat'), findsOneWidget);
    expect(find.bySemanticsIdentifier('nav_kategori'), findsOneWidget);
    expect(_iconColor(tester, AppStrings.dashboard), AppColors.primary);
    expect(_iconColor(tester, AppStrings.dompet), AppColors.primarySoft);

    await tester.tap(find.byTooltip(AppStrings.dompet));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.widgetWithText(AppPageHeader, AppStrings.dompetSaya),
      findsOneWidget,
    );
    expect(_iconColor(tester, AppStrings.dompet), AppColors.primary);
    expect(_iconColor(tester, AppStrings.dashboard), AppColors.primarySoft);

    await _waitFor(tester, find.text(AppStrings.belumAdaDompet));
    await tester.tap(find.text(AppStrings.tambahDompet));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.namaDompet), findsOneWidget);
    expect(find.text(AppStrings.hintNamaDompet), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.namaDompet), findsNothing);

    await tester.tap(find.byTooltip(AppStrings.transaksi));
    await tester.pump();
    await _waitFor(tester, find.text(AppStrings.belumBisaCatatTransaksi));
    expect(find.text(AppStrings.prasyaratCatatTransaksi), findsOneWidget);
    expect(find.text(AppStrings.simpanTransaksi), findsNothing);
    await tester.tap(find.text(AppStrings.dompet));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.widgetWithText(AppPageHeader, AppStrings.dompetSaya),
      findsOneWidget,
    );

    late int walletId;
    late int categoryId;
    await tester.runAsync(() async {
      walletId = await DatabaseHelper.instance.insertDompet(
        const Dompet(nama: 'Tunai'),
      );
      categoryId = await DatabaseHelper.instance.insertKategori(
        Kategori(nama: 'Gaji', jenis: AppStrings.pemasukan),
      );
      await tester.tap(find.byTooltip(AppStrings.transaksi));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.tambahTransaksi), findsOneWidget);
    await _waitFor(tester, find.text(AppStrings.jumlahRupiah));
    expect(find.text(AppStrings.dompet), findsOneWidget);
    expect(find.text(AppStrings.kategori), findsOneWidget);
    expect(find.text(AppStrings.catatan), findsOneWidget);
    expect(find.text(AppStrings.simpanTransaksi), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(AppTextField, AppStrings.tanggal),
        matching: find.byType(TextFormField),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppStrings.kembali));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(AppStrings.tambahTransaksi), findsNothing);
    await tester.runAsync(() async {
      await DatabaseHelper.instance.deleteDompet(walletId);
      await DatabaseHelper.instance.deleteKategori(categoryId);
    });

    await tester.tap(find.byTooltip(AppStrings.riwayat));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.widgetWithText(AppBar, AppStrings.riwayat), findsOneWidget);
    expect(_iconColor(tester, AppStrings.riwayat), AppColors.primary);

    await tester.tap(find.byTooltip(AppStrings.kategori));
    await tester.pump();
    await _waitFor(tester, find.text(AppStrings.belumAdaKategori));
    expect(find.text(AppStrings.kategori), findsOneWidget);
    expect(_iconColor(tester, AppStrings.kategori), AppColors.primary);

    await tester.tap(find.byTooltip(AppStrings.dashboard));
    await tester.pump();
    await _waitFor(tester, find.text(AppStrings.belumAdaData));
    expect(_iconColor(tester, AppStrings.dashboard), AppColors.primary);
    // Muat ulang tab dashboard selesai sebelum tes ditutup.
    await _drain(tester);
  });
}

Color _iconColor(WidgetTester tester, String tooltip) {
  final icon = tester.widget<ShellNavIcon>(
    find.descendant(
      of: find.byTooltip(tooltip),
      matching: find.byType(ShellNavIcon),
    ),
  );
  return icon.color;
}

Future<void> _drain(WidgetTester tester) async {
  for (var attempt = 0; attempt < 15; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 30));
  }
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 30));
    if (finder.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 300));
      return;
    }
  }
  expect(finder, findsOneWidget);
}
