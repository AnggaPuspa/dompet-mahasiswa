import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_radius.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/widgets/hero_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  Future<void> pumpHero(
    WidgetTester tester,
    Widget hero, {
    Size view = const Size(375, 812),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = view;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s22),
            child: Align(alignment: Alignment.topCenter, child: hero),
          ),
        ),
      ),
    );
  }

  testWidgets('hero menampilkan teks, ukuran frame, dan tombol', (
    tester,
  ) async {
    var taps = 0;
    await pumpHero(
      tester,
      HeroCard(
        caption: AppStrings.pengeluaranBulanIni,
        masuk: formatRupiah(0),
        keluar: formatRupiah(0),
        buttonLabel: AppStrings.lihatRiwayat,
        percent: 0,
        onButtonPressed: () => taps++,
      ),
    );

    expect(
      tester.getSize(find.byType(HeroCard)),
      const Size(375 - AppSpacing.s22 * 2, HeroCard.frameHeight),
    );
    final decoration = decorationOf(
      tester,
      find
          .descendant(
            of: find.byType(HeroCard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(decoration.color, AppColors.primary);
    expect(decoration.borderRadius, AppRadius.xlAll);
    expect(find.text(AppStrings.lihatRiwayat), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    await tester.tap(find.text(AppStrings.lihatRiwayat));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('di layar lebar kartu mengisi induk, bukan berhenti di 331', (
    tester,
  ) async {
    await pumpHero(
      tester,
      HeroCard(
        caption: AppStrings.budgetTerpakai,
        masuk: formatRupiah(0),
        keluar: formatRupiah(0),
        buttonLabel: AppStrings.lihatRiwayat,
        percent: 5,
      ),
      view: const Size(600, 800),
    );

    expect(
      tester.getSize(find.byType(HeroCard)).width,
      600 - AppSpacing.s22 * 2,
    );
    expect(tester.getSize(find.byType(HeroCard)).height, HeroCard.frameHeight);
  });

  testWidgets('maskot mengikuti persen budget', (tester) async {
    Future<void> harapkan(
      int percent,
      String berkas, {
      bool tanpaData = false,
    }) {
      return pumpHero(
        tester,
        HeroCard(
          caption: AppStrings.budgetTerpakai,
          masuk: formatRupiah(0),
          keluar: formatRupiah(0),
          buttonLabel: AppStrings.lihatRiwayat,
          percent: percent,
          tanpaData: tanpaData,
        ),
      ).then((_) {
        final gambar = tester.widget<Image>(find.byType(Image));
        expect((gambar.image as AssetImage).assetName, berkas);
      });
    }

    await harapkan(35, AppAssets.maskotSantai);
    expect(find.text('35%'), findsOneWidget);
    expect(
      decorationOf(tester, find.byKey(HeroCard.lencanaKey)).color,
      AppColors.surface,
    );

    await harapkan(65, AppAssets.maskotWaspada);
    expect(
      decorationOf(tester, find.byKey(HeroCard.lencanaKey)).color,
      AppColors.accentYellow,
    );

    await harapkan(90, AppAssets.maskotPanik);
    expect(find.byKey(HeroCard.garisKey), findsOneWidget);
    await harapkan(0, AppAssets.maskotDadah, tanpaData: true);
    expect(find.text('0%'), findsNothing);
    expect(find.byKey(HeroCard.garisKey), findsNothing);
  });
}
