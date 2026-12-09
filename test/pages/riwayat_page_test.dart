import 'dart:io';

import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/entities/transaksi.dart';
import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/main.dart';
import 'package:dompet_mahasiswa/pages/main_shell.dart';
import 'package:dompet_mahasiswa/pages/riwayat_page.dart';
import 'package:dompet_mahasiswa/theme/app_theme.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/color_helper.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/utils/date_format.dart';
import 'package:dompet_mahasiswa/widgets/app_filter_chip.dart';
import 'package:dompet_mahasiswa/widgets/empty_state.dart';
import 'package:dompet_mahasiswa/widgets/periode_menu.dart';
import 'package:dompet_mahasiswa/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/capture.dart';
import '../support/proof_fonts.dart';
import '../support/sqlite_setup.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    silenceDatabaseLockWarning();
  });

  late Directory directory;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('riwayat_');
    DatabaseHelper.pathResolver = () async {
      return path.join(directory.path, 'test.db');
    };
    await DatabaseHelper.reset();
  });

  tearDown(() async {
    await DatabaseHelper.reset();
    DatabaseHelper.pathResolver = DatabaseHelper.lokasiBawaan;
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  });

  testWidgets('kosong total beda dari kosong filter, filter tetap ada', (
    tester,
  ) async {
    await _pumpPage(tester);
    await _waitFor(tester, find.text(AppStrings.belumAdaTransaksi));

    expect(find.text(AppStrings.riwayatTransaksi), findsOneWidget);
    expect(find.text(AppStrings.pesanBelumAdaTransaksi), findsOneWidget);
    expect(find.text(AppStrings.tidakAdaTransaksi), findsNothing);
    expect(find.text(AppStrings.tidakAdaTransaksiFilter), findsNothing);
    expect(find.text(AppStrings.semua), findsOneWidget);
    expect(find.text(AppStrings.tambahTransaksi), findsNothing);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byType(TransactionCard), findsNothing);

    await _pumpIllustration(tester);
    await captureFinder(
      tester,
      find.byKey(const Key('proof-riwayat')),
      'riwayat-empty',
    );
  });

  testWidgets('filter bulan dan kategori mempersempit daftar', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final earlier = DateTime(now.year, now.month, 1);
    final lastMonth = DateTime(now.year, now.month - 1, 15);
    late int makanId;
    late int gajiId;

    await tester.runAsync(() async {
      final database = DatabaseHelper.instance;
      final gopay = await database.insertDompet(const Dompet(nama: 'GoPay'));
      final bri = await database.insertDompet(const Dompet(nama: 'Bank BRI'));
      makanId = await database.insertKategori(
        Kategori(nama: 'Makan', jenis: JenisKategori.pengeluaran.value),
      );
      gajiId = await database.insertKategori(
        Kategori(nama: 'Gaji', jenis: JenisKategori.pemasukan.value),
      );
      await database.insertTransaksi(
        Transaksi(
          dompetId: gopay,
          kategoriId: makanId,
          jumlah: 10000,
          tanggal: toIsoDate(lastMonth),
          catatan: 'Lalu',
        ),
      );
      await database.insertTransaksi(
        Transaksi(
          dompetId: bri,
          kategoriId: gajiId,
          jumlah: 500000,
          tanggal: toIsoDate(earlier),
          catatan: 'Jaga',
        ),
      );
      await database.insertTransaksi(
        Transaksi(
          dompetId: gopay,
          kategoriId: makanId,
          jumlah: 25000,
          tanggal: toIsoDate(today),
          catatan: 'Nasi',
        ),
      );
      await DatabaseHelper.reset();
    });

    await _pumpPage(tester);
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Nasi')),
    );

    expect(
      find.text(AppStrings.tanggalHariIni(formatTanggal(today))),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('Bank BRI', 'Jaga')),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Lalu')),
      findsNothing,
    );
    expect(find.text('-${formatRupiah(25000)}'), findsOneWidget);
    expect(find.text('+${formatRupiah(500000)}'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('-${formatRupiah(25000)}')).style?.color,
      colorForJenis(JenisKategori.pengeluaran.value),
    );
    expect(
      tester.widget<Text>(find.text('+${formatRupiah(500000)}')).style?.color,
      colorForJenis(JenisKategori.pemasukan.value),
    );
    expect(
      tester.getTopLeft(find.text('-${formatRupiah(25000)}')).dy,
      lessThan(tester.getTopLeft(find.text('+${formatRupiah(500000)}')).dy),
    );

    await captureFinder(
      tester,
      find.byKey(const Key('proof-riwayat')),
      'riwayat-list',
    );

    await tester.tap(find.byTooltip(AppStrings.pilihPeriode));
    await tester.pump();
    expect(find.byType(PeriodeMenu), findsOneWidget);
    expect(find.text(AppStrings.periodeBulanan), findsOneWidget);
    await captureFinder(
      tester,
      find.byKey(const Key('proof-riwayat')),
      'riwayat-filter-bulan',
    );
    await tester.tap(find.text(AppStrings.periodeBulanan));
    await tester.pump();

    await _tapIn(
      tester,
      find.byKey(const Key('riwayat-bulan')),
      find.descendant(
        of: find.byKey(const Key('riwayat-bulan')),
        matching: find.text(_shortMonth(lastMonth)),
      ),
    );
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Lalu')),
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Nasi')),
      findsNothing,
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('Bank BRI', 'Jaga')),
      findsNothing,
    );

    await _tapIn(
      tester,
      find.byKey(const Key('riwayat-kategori')),
      find.widgetWithText(AppFilterChip, 'Gaji'),
    );
    await _waitFor(tester, find.text(AppStrings.tidakAdaTransaksi));
    expect(find.text(AppStrings.tidakAdaTransaksiFilter), findsOneWidget);
    expect(find.text(AppStrings.tambahTransaksi), findsNothing);
    expect(find.text(AppStrings.belumAdaTransaksi), findsNothing);
    expect(find.text(AppStrings.pesanBelumAdaTransaksi), findsNothing);
    expect(find.text('Gaji'), findsWidgets);
    await _pumpIllustration(tester);
    await captureFinder(
      tester,
      find.byKey(const Key('proof-riwayat')),
      'riwayat-empty-filter',
    );

    await _tapIn(
      tester,
      find.byKey(const Key('riwayat-bulan')),
      find.descendant(
        of: find.byKey(const Key('riwayat-bulan')),
        matching: find.text(_shortMonth(now)),
      ),
    );
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('Bank BRI', 'Jaga')),
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Nasi')),
      findsNothing,
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Lalu')),
      findsNothing,
    );
    expect(find.byType(TransactionCard), findsOneWidget);

    await _tapIn(
      tester,
      find.byKey(const Key('riwayat-kategori')),
      find.widgetWithText(AppFilterChip, AppStrings.semua),
    );
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Nasi')),
    );
    expect(find.byType(TransactionCard), findsNWidgets(2));

    await _tapIn(
      tester,
      find.byKey(const Key('riwayat-kategori')),
      find.widgetWithText(AppFilterChip, 'Makan'),
    );
    await _waitUntilGone(
      tester,
      find.text(AppStrings.dompetDanCatatan('Bank BRI', 'Jaga')),
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Lalu')),
      findsNothing,
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Nasi')),
      findsOneWidget,
    );
    expect(find.byType(TransactionCard), findsOneWidget);

    await _tapIn(
      tester,
      find.byKey(const Key('riwayat-bulan')),
      find.descendant(
        of: find.byKey(const Key('riwayat-bulan')),
        matching: find.text(_shortMonth(lastMonth)),
      ),
    );
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Lalu')),
    );
    expect(
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Nasi')),
      findsNothing,
    );
    expect(find.byType(TransactionCard), findsOneWidget);
    await captureFinder(
      tester,
      find.byKey(const Key('proof-riwayat')),
      'riwayat-filter-kategori',
    );

    await tester.tap(find.byType(TransactionCard).first);
    await tester.pump();
    await _waitFor(tester, find.text(AppStrings.ubahTransaksi));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('GoPay', 'Lalu')),
    );
  });

  testWidgets('hapus batal mempertahankan data, konfirmasi menghapus', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final database = DatabaseHelper.instance;
      final wallet = await database.insertDompet(const Dompet(nama: 'Tunai'));
      final category = await database.insertKategori(
        Kategori(nama: 'Makan', jenis: JenisKategori.pengeluaran.value),
      );
      await database.insertTransaksi(
        Transaksi(
          dompetId: wallet,
          kategoriId: category,
          jumlah: 25000,
          tanggal: toIsoDate(DateTime.now()),
          catatan: 'Nasi',
        ),
      );
      await DatabaseHelper.reset();
    });

    await _pumpPage(tester);
    await _waitFor(
      tester,
      find.text(AppStrings.dompetDanCatatan('Tunai', 'Nasi')),
    );

    await _tapHapusDiForm(tester);
    await _waitFor(tester, find.text(AppStrings.hapusTransaksiJudul));
    expect(find.text(AppStrings.hapusTransaksiPesan), findsOneWidget);
    expect(find.text(AppStrings.hapus), findsWidgets);
    expect(find.text(AppStrings.batal), findsOneWidget);

    await captureFinder(
      tester,
      find.byKey(const Key('proof-riwayat')),
      'riwayat-hapus',
    );

    await tester.tap(find.text(AppStrings.batal));
    await tester.pump();
    await _waitUntilGone(tester, find.text(AppStrings.hapusTransaksiJudul));
    final afterCancel = await tester.runAsync(
      () => DatabaseHelper.instance.getAllTransaksi(),
    );
    expect(afterCancel, hasLength(1));

    await _tapHapusDiFormYangTerbuka(tester);
    await _waitFor(tester, find.text(AppStrings.hapusTransaksiJudul));
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.hapus).last);
    });
    await _waitFor(tester, find.text(AppStrings.transaksiDihapus));
    await _waitFor(tester, find.text(AppStrings.belumAdaTransaksi));
    expect(
      find.text(AppStrings.dompetDanCatatan('Tunai', 'Nasi')),
      findsNothing,
    );
    final afterDelete = await tester.runAsync(
      () => DatabaseHelper.instance.getAllTransaksi(),
    );
    expect(afterDelete, isEmpty);
  });

  testWidgets('gagal memuat menampilkan snackbar dan coba lagi', (
    tester,
  ) async {
    var fail = true;
    DatabaseHelper.pathResolver = () async {
      if (fail) {
        throw StateError('offline');
      }
      return path.join(directory.path, 'test.db');
    };
    await DatabaseHelper.reset();

    await _pumpPage(tester);
    await _waitFor(tester, find.text(AppStrings.cobaLagi));
    expect(find.text(AppStrings.gagalMemuatRiwayat), findsWidgets);

    fail = false;
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.cobaLagi));
    });
    await _waitFor(tester, find.text(AppStrings.belumAdaTransaksi));
    expect(find.text(AppStrings.cobaLagi), findsNothing);
  });

  testWidgets('hapus transaksi mengubah saldo saat dashboard dibuka lagi', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final database = DatabaseHelper.instance;
      final wallet = await database.insertDompet(const Dompet(nama: 'Tunai'));
      final category = await database.insertKategori(
        Kategori(nama: 'Gaji', jenis: JenisKategori.pemasukan.value),
      );
      await database.insertTransaksi(
        Transaksi(
          dompetId: wallet,
          kategoriId: category,
          jumlah: 100000,
          tanggal: toIsoDate(DateTime.now()),
        ),
      );
      await DatabaseHelper.reset();
    });

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.runAsync(loadProofFonts);
    await tester.runAsync(() => tester.pumpWidget(const DompetMahasiswaApp()));
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.mulaiSekarang));
      await tester.pump();
    });
    await _waitFor(
      tester,
      find.text(AppStrings.totalNominal(formatRupiah(100000))),
    );

    await tester.tap(find.byTooltip(AppStrings.riwayat));
    await tester.pump();
    await _waitFor(tester, find.byType(TransactionCard));
    await _tapHapusDiForm(tester);
    await _waitFor(tester, find.text(AppStrings.hapusTransaksiJudul));
    await tester.runAsync(() async {
      await tester.tap(find.text(AppStrings.hapus).last);
    });
    await _waitFor(tester, find.text(AppStrings.transaksiDihapus));
    await _waitFor(tester, find.text(AppStrings.riwayatTransaksi));
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pump(const Duration(milliseconds: 300));

    await _tapNav(tester, 'nav_dashboard');
    await _advanceRoute(tester);
    await tester.pump();
    await _waitFor(tester, find.text(AppStrings.totalNominal(formatRupiah(0))));
    expect(
      find.text(AppStrings.totalNominal(formatRupiah(100000))),
      findsNothing,
    );
  });
}

Future<void> _tapNav(WidgetTester tester, String semanticsId) async {
  await tester.ensureVisible(find.byType(ShellNavigationBar));
  final tab = find.bySemanticsIdentifier(semanticsId);
  await _waitFor(tester, tab);
  final target = tester.getRect(tab).center;
  await tester.tapAt(target);
}

Future<void> _advanceRoute(WidgetTester tester) async {
  for (var attempt = 0; attempt < 15; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _openUbahTransaksi(WidgetTester tester) async {
  await tester.tap(find.byType(TransactionCard).first);
  await _waitFor(tester, find.text(AppStrings.ubahTransaksi));
  await _waitFor(tester, find.byKey(const Key('transaksi_hapus')));
  await _advanceRoute(tester);
}

Future<void> _tapHapusDiForm(WidgetTester tester) async {
  await _openUbahTransaksi(tester);
  await tester.tap(find.byKey(const Key('transaksi_hapus')));
  await tester.pump();
}

Future<void> _tapHapusDiFormYangTerbuka(WidgetTester tester) async {
  await _waitFor(tester, find.byKey(const Key('transaksi_hapus')));
  await tester.tap(find.byKey(const Key('transaksi_hapus')));
  await tester.pump();
}

Future<void> _pumpPage(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(375, 812);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.runAsync(loadProofFonts);
  await tester.runAsync(
    () => tester.pumpWidget(
      RepaintBoundary(
        key: const Key('proof-riwayat'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const RiwayatPage(),
        ),
      ),
    ),
  );
}

Future<void> _tapIn(
  WidgetTester tester,
  Finder scrollableOf,
  Finder target,
) async {
  await tester.scrollUntilVisible(
    target,
    48,
    scrollable: find.descendant(
      of: scrollableOf,
      matching: find.byType(Scrollable),
    ),
  );
  await tester.tap(target);
  await tester.pump();
}

Future<void> _pumpIllustration(WidgetTester tester) async {
  for (var attempt = 0; attempt < 40; attempt++) {
    final finder = find.byType(RawLottie);
    if (finder.evaluate().isNotEmpty) {
      final progress = tester.widget<RawLottie>(finder).progress;
      if (progress >= 0.84 && progress <= 0.95) {
        return;
      }
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 50; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 30));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  expect(finder, findsOneWidget);
}

Future<void> _waitUntilGone(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 50; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 30));
    if (finder.evaluate().isEmpty) {
      return;
    }
  }
  expect(finder, findsNothing);
}

String _shortMonth(DateTime date) {
  final label = formatBulanTahunPendek(date);
  final space = label.indexOf(' ');
  return space < 0 ? label : label.substring(0, space);
}
