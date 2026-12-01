import 'dart:math' as math;

import 'package:dompet_mahasiswa/pages/main_shell.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

/// Layar pembuka. Ukuran frame Figma 375×812.
///
/// Ilustrasinya berkas Lottie, bukan gambar yang disusun ulang.
/// Satu putaran selesai, layar pindah sendiri ke dashboard.
/// Latar noda memakai berkas yang sama dengan halaman kategori.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.onMulai});

  /// Kalau diisi, tombol memanggil ini dan tidak membuka shell.
  /// Dipakai tes supaya tidak ikut memuat database.
  final VoidCallback? onMulai;

  /// Jarak judul ke paragraf di frame. Bukan token jarak.
  static const double _jarakJudul = 26;

  /// Lebar paragraf di frame, supaya patah barisnya sama.
  static const double _lebarParagraf = 266;

  /// Lebar ilustrasi di frame. Komposisi Lottie-nya persegi 1024.
  static const double _ilustrasi = 286;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animasi;
  var _sudahPindah = false;

  @override
  void initState() {
    super.initState();
    _animasi = AnimationController(vsync: this);
    _animasi.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _pindah();
      }
    });
  }

  @override
  void dispose() {
    _animasi.dispose();
    super.dispose();
  }

  void _saatSiap(LottieComposition composition) {
    if (!mounted) return;
    _animasi.duration = composition.duration;
    // Tes mematikan animasi. Kalau tetap dijalankan, tes yang
    // menekan tombol ikut pindah sebelum sempat menekan.
    if (MediaQuery.disableAnimationsOf(context)) return;
    // Mulai di frame berikut. Memulai di tengah pemuatan aset
    // membuat ticker tidak ikut waktu tes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _animasi.status != AnimationStatus.dismissed) return;
      _animasi.forward();
    });
  }

  void _pindah() {
    if (_sudahPindah || !mounted) return;
    _sudahPindah = true;
    final langsung = widget.onMulai;
    if (langsung != null) {
      langsung();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.kategoriBackground, fit: BoxFit.cover),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s22,
                0,
                AppSpacing.s22,
                AppSpacing.s24,
              ),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Lottie.asset(
                    AppAssets.splash,
                    controller: _animasi,
                    onLoaded: _saatSiap,
                    width: SplashPage._ilustrasi,
                    height: SplashPage._ilustrasi,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        width: SplashPage._ilustrasi,
                        height: SplashPage._ilustrasi,
                      );
                    },
                  ),
                  const Spacer(),
                  Text(
                    AppStrings.appName,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.heading24,
                  ),
                  const SizedBox(height: SplashPage._jarakJudul),
                  Align(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: SplashPage._lebarParagraf,
                      ),
                      child: Text(
                        AppStrings.splashRingkas,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  SizedBox(
                    height: AppButton.frameHeight,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        AppButton(
                          label: AppStrings.mulaiSekarang,
                          onPressed: _pindah,
                        ),
                        const Positioned(
                          right: AppSpacing.s22,
                          child: IgnorePointer(child: _PanahMulai()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PanahMulai extends StatelessWidget {
  const _PanahMulai();

  @override
  Widget build(BuildContext context) {
    // Berkasnya panah kiri. Frame memutarnya 180 derajat supaya mengarah kanan.
    return Transform.rotate(
      angle: math.pi,
      child: SvgPicture.asset(
        AppAssets.splashArrow,
        excludeFromSemantics: true,
      ),
    );
  }
}
