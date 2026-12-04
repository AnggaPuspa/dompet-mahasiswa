import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_radius.dart';
import 'package:dompet_mahasiswa/theme/app_shadows.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:dompet_mahasiswa/widgets/icon_tile.dart';
import 'package:flutter/material.dart';

/// Dropdown form. API-nya sama dengan pemakaian di form kategori:
/// [label], [options] (nilai ke teks), [onChanged], dan [initialValue].
///
/// [onChanged] null membuat field nonaktif. [validator] menampilkan pesan
/// di bawah field, sama seperti field teks. Taps opens a compact bottom sheet
/// instead of the full-screen material dropdown menu.
class AppDropdownFormField<T> extends FormField<T> {
  AppDropdownFormField({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    super.initialValue,
    super.validator,
    this.icon,
  }) : super(
         builder: (field) {
           final enabled = onChanged != null;
           final selected = options[field.value];
           return Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
               DecoratedBox(
                 decoration: BoxDecoration(
                   borderRadius: AppRadius.mdAll,
                   boxShadow: AppShadows.card,
                   border: field.hasError
                       ? Border.all(color: AppColors.danger)
                       : null,
                 ),
                 child: Material(
                   color: AppColors.surface,
                   borderRadius: AppRadius.mdAll,
                   clipBehavior: Clip.antiAlias,
                   child: InkWell(
                     onTap: enabled
                         ? () async {
                             final picked = await showModalBottomSheet<T>(
                               context: field.context,
                               isScrollControlled: true,
                               backgroundColor: Colors.transparent,
                               builder: (context) {
                                 return _PickerSheet<T>(
                                   title: label,
                                   options: options,
                                   selected: field.value,
                                 );
                               },
                             );
                             if (picked == null || !field.mounted) return;
                             field.didChange(picked);
                             onChanged(picked);
                           }
                         : null,
                     child: Padding(
                       padding: AppTextField.formFieldPadding,
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(
                             label,
                             maxLines: 1,
                             overflow: TextOverflow.ellipsis,
                             style: AppTextStyles.label.copyWith(
                               color: field.hasError
                                   ? AppColors.danger
                                   : AppColors.textMuted,
                             ),
                           ),
                           const SizedBox(height: AppSpacing.s2),
                           SizedBox(
                             height: AppSpacing.s24,
                             child: Row(
                               children: [
                                 if (icon != null) ...[
                                   IconTile(
                                     icon: icon,
                                     background: AppColors.tintPink,
                                     foreground: AppColors.accentPink,
                                   ),
                                   const SizedBox(width: AppSpacing.s12),
                                 ],
                                 Expanded(
                                   child: Text(
                                     selected ?? '',
                                     maxLines: 1,
                                     overflow: TextOverflow.ellipsis,
                                     style: AppTextStyles.bodyStrong.copyWith(
                                       color: enabled
                                           ? AppColors.text
                                           : AppColors.textMuted,
                                     ),
                                   ),
                                 ),
                                 Icon(
                                   Icons.keyboard_arrow_down,
                                   size: AppSpacing.s24,
                                   color: enabled
                                       ? AppColors.text
                                       : AppColors.textMuted,
                                 ),
                               ],
                             ),
                           ),
                         ],
                       ),
                     ),
                   ),
                 ),
               ),
               if (field.errorText case final message?) ...[
                 const SizedBox(height: AppSpacing.s8),
                 Padding(
                   padding: const EdgeInsets.only(left: AppSpacing.s4),
                   child: Text(
                     message,
                     style: AppTextStyles.caption.copyWith(
                       color: AppColors.danger,
                     ),
                   ),
                 ),
               ],
             ],
           );
         },
       );

  final String label;
  final Map<T, String> options;
  final ValueChanged<T?>? onChanged;
  final Widget? icon;

  /// Lebar frame Figma FormField/Select. Di form, field mengisi lebar induk.
  static const double frameWidth = 331;

  /// Lebar slot prefix: padding kiri-kanan + tile 24.
  static const double prefixIconWidth =
      AppSpacing.s12 + IconTile.frameExtent + AppSpacing.s12;
}

class _PickerSheet<T> extends StatelessWidget {
  const _PickerSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final Map<T, String> options;
  final T? selected;

  static const double _itemExtent = 48;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.42;
    final listHeight = (options.length * _itemExtent).clamp(0.0, maxHeight);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          boxShadow: AppShadows.card,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSpacing.s8),
              Container(
                width: AppSpacing.s32,
                height: AppSpacing.s4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s22,
                  AppSpacing.s16,
                  AppSpacing.s22,
                  AppSpacing.s8,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: AppTextStyles.heading19),
                ),
              ),
              SizedBox(
                height: listHeight,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    0,
                    AppSpacing.s16,
                    AppSpacing.s16,
                  ),
                  itemCount: options.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s4),
                  itemBuilder: (context, index) {
                    final entry = options.entries.elementAt(index);
                    final isSelected = entry.key == selected;
                    return Material(
                      color: isSelected
                          ? AppColors.tintLilac
                          : AppColors.surface,
                      borderRadius: AppRadius.mdAll,
                      child: InkWell(
                        onTap: () => Navigator.pop(context, entry.key),
                        borderRadius: AppRadius.mdAll,
                        child: SizedBox(
                          height: _itemExtent,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s16,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: isSelected
                                        ? AppTextStyles.bodyStrong.copyWith(
                                            color: AppColors.primary,
                                          )
                                        : AppTextStyles.body,
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check,
                                    size: AppSpacing.s20,
                                    color: AppColors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
