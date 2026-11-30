import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/date_format.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:dompet_mahasiswa/widgets/app_dropdown_form_field.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TransaksiFormPage extends StatefulWidget {
  const TransaksiFormPage({super.key, this.id});

  final int? id;

  @override
  State<TransaksiFormPage> createState() => _TransaksiFormPageState();
}

class _TransaksiFormPageState extends State<TransaksiFormPage> {
  late DateTime _date = DateUtils.dateOnly(DateTime.now());
  late final _dateController = TextEditingController(
    text: formatTanggal(_date),
  );

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
    );
    if (!mounted || date == null) return;
    _date = date;
    _dateController.text = formatTanggal(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.kategoriBackground, fit: BoxFit.cover),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s22,
                vertical: AppSpacing.s28,
              ),
              child: Form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppPageHeader(
                      title: widget.id == null
                          ? AppStrings.tambahTransaksi
                          : AppStrings.ubahTransaksi,
                      showBack: true,
                    ),
                    const SizedBox(height: AppSpacing.s28),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          AppDropdownFormField<int>(
                            label: AppStrings.dompet,
                            options: const {},
                            onChanged: null,
                            icon: SvgPicture.asset(AppAssets.transaksiDompet),
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          AppDropdownFormField<int>(
                            label: AppStrings.kategori,
                            options: const {},
                            onChanged: null,
                            icon: SvgPicture.asset(AppAssets.transaksiKategori),
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          const AppTextField(
                            label: AppStrings.jumlahRupiah,
                            hint: AppStrings.hintJumlahTransaksi,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          AppTextField(
                            label: AppStrings.tanggal,
                            controller: _dateController,
                            readOnly: true,
                            onTap: _pickDate,
                            prefixIcon: SvgPicture.asset(
                              AppAssets.transaksiTanggal,
                            ),
                            suffixIcon: GestureDetector(
                              onTap: _pickDate,
                              child: SizedBox.square(
                                dimension: AppSpacing.s24,
                                child: Center(
                                  child: SvgPicture.asset(
                                    AppAssets.transaksiDropdown,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s24),
                          const AppTextField(
                            label: AppStrings.catatan,
                            hint: AppStrings.hintCatatan,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s28),
                    const AppButton(
                      label: AppStrings.simpanTransaksi,
                      onPressed: null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
