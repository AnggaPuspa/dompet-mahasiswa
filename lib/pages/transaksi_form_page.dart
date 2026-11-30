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
  final _form = GlobalKey<FormState>();
  static final _integer = RegExp(r'^-?[0-9]+$');

  String? _validateAmount(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return AppStrings.jumlahWajib;
    final amount = _integer.hasMatch(input) ? int.tryParse(input) : null;
    if (amount == null) return AppStrings.jumlahHarusAngka;
    if (amount <= 0) return AppStrings.jumlahHarusLebihDari0;
    return null;
  }

  void _submit() {
    _form.currentState?.validate();
  }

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
                key: _form,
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
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppDropdownFormField<int>(
                              label: AppStrings.dompet,
                              options: const {},
                              onChanged: null,
                              validator: (value) =>
                                  value == null ? AppStrings.dompetWajib : null,
                              icon: SvgPicture.asset(AppAssets.transaksiDompet),
                            ),
                            const SizedBox(height: AppSpacing.s24),
                            AppDropdownFormField<int>(
                              label: AppStrings.kategori,
                              options: const {},
                              onChanged: null,
                              validator: (value) => value == null
                                  ? AppStrings.kategoriWajib
                                  : null,
                              icon: SvgPicture.asset(
                                AppAssets.transaksiKategori,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s24),
                            AppTextField(
                              label: AppStrings.jumlahRupiah,
                              hint: AppStrings.hintJumlahTransaksi,
                              keyboardType: TextInputType.number,
                              validator: _validateAmount,
                            ),
                            const SizedBox(height: AppSpacing.s24),
                            AppTextField(
                              label: AppStrings.tanggal,
                              controller: _dateController,
                              readOnly: true,
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? AppStrings.tanggalWajib
                                  : null,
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
                            AppTextField(
                              label: AppStrings.catatan,
                              hint: AppStrings.hintCatatan,
                              maxLines: 3,
                              validator: (value) =>
                                  (value?.characters.length ?? 0) > 200
                                  ? AppStrings.catatanMax200
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s28),
                    AppButton(
                      label: AppStrings.simpanTransaksi,
                      onPressed: _submit,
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
