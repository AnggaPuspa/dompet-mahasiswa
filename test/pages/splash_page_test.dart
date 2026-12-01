import 'package:dompet_mahasiswa/pages/splash_page.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

void main() {
  testWidgets('splash menampilkan ilustrasi, teks, dan tombol mulai', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);

    var mulai = 0;
    await tester.pumpWidget(
      MaterialApp(home: SplashPage(onMulai: () => mulai++)),
    );

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.splashRingkas), findsOneWidget);
    expect(find.text(AppStrings.mulaiSekarang), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);
    expect(find.byType(LottieBuilder), findsOneWidget);
    await _tungguIlustrasi(tester);

    await tester.tap(find.text(AppStrings.mulaiSekarang));
    await tester.pump();
    expect(mulai, 1);
  });

  testWidgets('setelah animasi selesai pindah sendiri', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var mulai = 0;
    await tester.pumpWidget(
      MaterialApp(home: SplashPage(onMulai: () => mulai++)),
    );
    await _tungguIlustrasi(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(mulai, 1);
  });
}

Future<void> _tungguIlustrasi(WidgetTester tester) async {
  for (var attempt = 0; attempt < 40; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final gambar = find.byType(RawLottie);
    if (gambar.evaluate().isNotEmpty &&
        tester.widget<RawLottie>(gambar).composition != null) {
      return;
    }
  }
  fail('ilustrasi splash tidak termuat');
}
