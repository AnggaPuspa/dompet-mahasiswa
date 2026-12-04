import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_radius.dart';
import 'package:dompet_mahasiswa/theme/app_shadows.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dompet_mahasiswa/utils/color_helper.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/widgets/app_badge.dart';
import 'package:dompet_mahasiswa/widgets/icon_tile.dart';
import 'package:flutter/material.dart';

/// Kartu transaksi 331×94, sudut [AppRadius.md], bayangan [AppShadows.card].
///
/// [jumlah] selalu positif. Tanda +/− mengikuti [jenis]
/// (`'Pemasukan'` atau `'Pengeluaran'`), lewat [formatRupiah].
/// Warna nominal dan badge memakai [colorForJenis] / [backgroundForJenis].
/// [dateLabel] sudah diformat pemanggil, misalnya lewat formatTanggal.
class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.jenis,
    required this.title,
    required this.subtitle,
    required this.dateLabel,
    required this.jumlah,
    this.icon,
    this.onTap,
    this.onDelete,
    this.deleteIdentifier,
    this.fullWidth = false,
  });

  final String jenis;
  final String title;
  final String subtitle;
  final String dateLabel;
  final int jumlah;
  final Widget? icon;
  final VoidCallback? onTap;

  /// Tombol hapus di pojok kartu. Kosong berarti kartu tidak bisa dihapus dari sini.
  final VoidCallback? onDelete;

  /// Identifier semantik tombol hapus, untuk uji di luar Flutter.
  final String? deleteIdentifier;

  /// Lebar mengisi induk; default lebar tetap 331 seperti frame Figma.
  final bool fullWidth;

  static const double frameWidth = 331;
  static const double frameHeight = 94;

  @override
  Widget build(BuildContext context) {
    final jenisWarna = colorForJenis(jenis);
    return SizedBox(
      width: fullWidth ? double.infinity : frameWidth,
      height: frameHeight,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.mdAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTheme(
                    data: IconThemeData(
                      color: jenisWarna,
                      size: AppSpacing.s24,
                    ),
                    child: SizedBox(
                      width: AppSpacing.s24,
                      height: AppSpacing.s24,
                      child: icon ?? const Icon(Icons.receipt_outlined),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: _Left(
                      subtitle: subtitle,
                      title: title,
                      dateLabel: dateLabel,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  _Right(
                    jenis: jenis,
                    jumlahTeks: _jumlahTeks,
                    badgeLabel: _badgeLabel,
                    warna: jenisWarna,
                    onDelete: onDelete,
                    deleteIdentifier: deleteIdentifier,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _jumlahTeks {
    final nominal = formatRupiah(jumlah.abs());
    return switch (JenisKategori.parse(jenis)) {
      JenisKategori.pemasukan => '+$nominal',
      JenisKategori.pengeluaran => '-$nominal',
    };
  }

  String get _badgeLabel {
    return switch (JenisKategori.parse(jenis)) {
      JenisKategori.pemasukan => AppStrings.pemasukan,
      JenisKategori.pengeluaran => AppStrings.pengeluaran,
    };
  }
}

class _Left extends StatelessWidget {
  const _Left({
    required this.subtitle,
    required this.title,
    required this.dateLabel,
  });

  final String subtitle;
  final String title;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyStrong,
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.s4),
        Row(
          children: [
            SvgPicture.asset(
              AppAssets.timeCircle,
              width: IconTile.glyphExtent,
              height: IconTile.glyphExtent,
            ),
            const SizedBox(width: AppSpacing.s6),
            Flexible(
              child: Text(
                dateLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primarySoft,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Right extends StatelessWidget {
  const _Right({
    required this.jenis,
    required this.jumlahTeks,
    required this.badgeLabel,
    required this.warna,
    required this.onDelete,
    required this.deleteIdentifier,
  });

  final String jenis;
  final String jumlahTeks;
  final String badgeLabel;
  final Color warna;
  final VoidCallback? onDelete;
  final String? deleteIdentifier;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (onDelete != null) ...[
          Semantics(
            identifier: deleteIdentifier,
            child: AppIconButton(
              variant: IconTileVariant.delete,
              onPressed: onDelete,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(
            jumlahTeks,
            style: AppTextStyles.bodyStrong.copyWith(color: warna),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: AppBadge(label: badgeLabel, jenis: jenis),
        ),
      ],
    );
  }
}
