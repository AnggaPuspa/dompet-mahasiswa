import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Satu pilihan di bar filter. [value] boleh null, misalnya "Semua".
class AppFilterOption<T> {
  const AppFilterOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Chip pil Figma (Chip/Selected dan Chip/Default).
///
/// Pengganti `ChoiceChip` mentah. Terpilih: latar primary, teks putih tebal.
/// Tidak terpilih: latar lilac, teks primary.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;

  /// Tinggi pil. Spec chip Material 3.
  static const double visualHeight = 32;

  /// Target sentuh. Material menaruhnya di luar tinggi visual 32.
  static const double hitExtent = 48;

  @override
  Widget build(BuildContext context) {
    final background = selected ? AppColors.primary : AppColors.tintLilac;
    final foreground = selected ? AppColors.onPrimary : AppColors.primary;
    final style = (selected ? AppTextStyles.bodyStrong : AppTextStyles.body)
        .copyWith(color: foreground);

    return SizedBox(
      height: hitExtent,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onSelected,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            child: Material(
              color: background,
              shape: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                child: SizedBox(
                  height: visualHeight,
                  child: Center(child: Text(label, style: style)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deretan [AppFilterChip] dengan jarak [AppSpacing.s12].
///
/// Keluarga yang sama dengan PeriodeChips: ini filter pil (Semua /
/// Pemasukan / Pengeluaran), PeriodeChips adalah kartu periode.
///
/// Contoh pengganti filter daftar kategori:
/// ```dart
/// AppFilterChipBar<JenisKategori?>(
///   options: [
///     AppFilterOption(value: null, label: AppStrings.semua),
///     AppFilterOption(
///       value: JenisKategori.pemasukan,
///       label: AppStrings.pemasukan,
///     ),
///     AppFilterOption(
///       value: JenisKategori.pengeluaran,
///       label: AppStrings.pengeluaran,
///     ),
///   ],
///   selected: filter,
///   onSelected: (value) => setState(() => filter = value),
/// )
/// ```
class AppFilterChipBar<T> extends StatelessWidget {
  const AppFilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    this.onSelected,
  });

  final List<AppFilterOption<T>> options;
  final T selected;
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppFilterChip.hitExtent,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.s8),
        itemBuilder: (context, index) {
          final option = options[index];
          return AppFilterChip(
            label: option.label,
            selected: option.value == selected,
            onSelected: onSelected == null
                ? null
                : () => onSelected!(option.value),
          );
        },
      ),
    );
  }
}
