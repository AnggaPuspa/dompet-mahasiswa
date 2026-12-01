import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_radius.dart';
import 'package:dompet_mahasiswa/theme/app_shadows.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:flutter/material.dart';

/// Suasana maskot di kartu budget.
///
/// Kosong memakai dadah. Di bawah 50 santai, 50 sampai 80 waspada,
/// di atas 80 panik. Ambang ini dari lembar mockup, bukan dari Figma lama.
enum SuasanaBudget { dadah, santai, waspada, panik }

/// Kartu budget. Sudut [AppRadius.xl], bayangan [AppShadows.hero].
///
/// Lebar mengikuti induk. Maskot berdiri di kanan dan kepalanya
/// keluar dari kartu ungu. Berkas yang dipanggil adalah gambar 1x;
/// layar 2x dan 3x mengambil folder `2.0x` dan `3.0x` sendiri.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.caption,
    required this.masuk,
    required this.keluar,
    required this.buttonLabel,
    required this.percent,
    this.tanpaData = false,
    this.onButtonPressed,
  });

  final String caption;

  /// Nominal rupiah yang sudah diformat. Kartu yang menulis Masuk/Keluar.
  final String masuk;
  final String keluar;
  final String buttonLabel;

  /// Angka 0 sampai 100. Lencana dan garis mengikutinya.
  final int percent;

  /// Belum ada pemasukan maupun pengeluaran. Maskotnya dadah,
  /// tanpa lencana persen.
  final bool tanpaData;

  final VoidCallback? onButtonPressed;

  /// Tinggi kartu ungu. Kepala maskot dilukis di atasnya,
  /// tanpa ikut mendorong kartu turun.
  static const double cardHeight = 146;

  /// Maskot sengaja lebih besar dari kartu: kepala dan sisi kanannya keluar.
  /// Bukan piksel berkas 2.0x. Flutter tetap memilih 2.0x atau 3.0x sendiri.
  static const double mascotWidth = 156;
  static const double mascotHeight = 182;

  static const double frameHeight = cardHeight;

  static const Key lencanaKey = Key('lencana-budget');
  static const Key garisKey = Key('garis-budget');

  @override
  Widget build(BuildContext context) {
    final suasana = _suasana;
    final tampilLencana = suasana != SuasanaBudget.dadah;
    return SizedBox(
      width: double.infinity,
      height: frameHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: cardHeight,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: AppRadius.xlAll,
                boxShadow: AppShadows.hero,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s16,
                  _ruangMaskot,
                  AppSpacing.s16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primaryTint,
                            ),
                          ),
                        ),
                        if (tampilLencana) ...[
                          const SizedBox(width: AppSpacing.s8),
                          _Lencana(percent: _percent, suasana: suasana),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: [
                        Expanded(
                          child: _Angka(
                            label: AppStrings.masuk,
                            nominal: masuk,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: _Angka(
                            label: AppStrings.keluar,
                            nominal: keluar,
                          ),
                        ),
                      ],
                    ),
                    if (suasana != SuasanaBudget.dadah) ...[
                      const SizedBox(height: AppSpacing.s4),
                      _GarisBudget(percent: _percent, suasana: suasana),
                    ],
                    const Spacer(),
                    _HeroPill(label: buttonLabel, onPressed: onButtonPressed),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -AppSpacing.s12,
            bottom: 0,
            child: IgnorePointer(
              child: Image.asset(
                _berkas(suasana),
                width: mascotWidth,
                height: mascotHeight,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  SuasanaBudget get _suasana {
    if (tanpaData) {
      return SuasanaBudget.dadah;
    }
    if (_percent < 50) {
      return SuasanaBudget.santai;
    }
    if (_percent <= 80) {
      return SuasanaBudget.waspada;
    }
    return SuasanaBudget.panik;
  }

  int get _percent {
    if (percent < 0) {
      return 0;
    }
    if (percent > 100) {
      return 100;
    }
    return percent;
  }
}

/// Nominal dan garis mengisi sisa lebar di kiri maskot, lalu berhenti
/// 8 px sebelum gambar. Bagian maskot yang keluar tidak ikut dihitung.
const double _ruangMaskot =
    HeroCard.mascotWidth - AppSpacing.s12 + AppSpacing.s8;

String _berkas(SuasanaBudget suasana) {
  return switch (suasana) {
    SuasanaBudget.dadah => AppAssets.maskotDadah,
    SuasanaBudget.santai => AppAssets.maskotSantai,
    SuasanaBudget.waspada => AppAssets.maskotWaspada,
    SuasanaBudget.panik => AppAssets.maskotPanik,
  };
}

class _Angka extends StatelessWidget {
  const _Angka({required this.label, required this.nominal});

  final String label;
  final String nominal;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.labelNominal(label, nominal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.primaryTint),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            nominal,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyStrong.copyWith(
              color: AppColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Lencana extends StatelessWidget {
  const _Lencana({required this.percent, required this.suasana});

  final int percent;
  final SuasanaBudget suasana;

  @override
  Widget build(BuildContext context) {
    final kuning =
        suasana == SuasanaBudget.waspada || suasana == SuasanaBudget.panik;
    return DecoratedBox(
      key: HeroCard.lencanaKey,
      decoration: BoxDecoration(
        color: kuning ? AppColors.accentYellow : AppColors.surface,
        borderRadius: AppRadius.fullAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s2,
        ),
        child: Text(
          '$percent%',
          style: AppTextStyles.captionStrong.copyWith(
            color: kuning ? AppColors.text : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _GarisBudget extends StatelessWidget {
  const _GarisBudget({required this.percent, required this.suasana});

  final int percent;
  final SuasanaBudget suasana;

  @override
  Widget build(BuildContext context) {
    final isi = switch (suasana) {
      SuasanaBudget.dadah => 0.0,
      SuasanaBudget.santai => percent / 100,
      SuasanaBudget.waspada || SuasanaBudget.panik => percent / 100,
    };
    final warnaIsi = suasana == SuasanaBudget.santai
        ? AppColors.onPrimary
        : AppColors.accentYellow;
    return Semantics(
      label: '$percent%',
      child: SizedBox(
        key: HeroCard.garisKey,
        height: AppSpacing.s8,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: AppRadius.fullAll,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: AppColors.primaryTint),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: isi,
                child: ColoredBox(color: warnaIsi),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.fullAll),
      child: InkWell(
        onTap: onPressed,
        customBorder: const RoundedRectangleBorder(
          borderRadius: AppRadius.fullAll,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s8,
          ),
          child: Text(
            label,
            style: AppTextStyles.bodyStrong.copyWith(color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}
