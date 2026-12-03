import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/value_objects/nama_dompet.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

class DompetFormPage extends StatefulWidget {
  const DompetFormPage({super.key, this.id});

  final int? id;

  @override
  State<DompetFormPage> createState() => _DompetFormPageState();
}

class _DompetFormPageState extends State<DompetFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _saldo = TextEditingController();
  late bool _memuat = widget.id != null;
  bool _menyimpan = false;
  String? _galatMuat;

  @override
  void initState() {
    super.initState();
    final id = widget.id;
    if (id != null) _muat(id);
  }

  @override
  void dispose() {
    _nama.dispose();
    _saldo.dispose();
    super.dispose();
  }

  Future<void> _muat(int id) async {
    final Dompet? dompet;
    final int saldo;
    try {
      dompet = await DatabaseHelper.instance.getDompetById(id);
      saldo = dompet == null
          ? 0
          : await DatabaseHelper.instance.getSaldoDompet(id);
    } catch (_) {
      if (mounted) _tampilkanGalatMuat(AppStrings.gagalMemuatFormDompet);
      return;
    }
    if (!mounted) return;
    if (dompet == null) {
      _tampilkanGalatMuat(AppStrings.dompetTidakDitemukan);
      return;
    }
    _nama.text = dompet.nama;
    _saldo.text = formatRupiah(saldo);
    setState(() => _memuat = false);
  }

  void _tampilkanGalatMuat(String pesan) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      showErrorSnackbar(context, pesan);
      navigator.pop();
      return;
    }
    setState(() {
      _memuat = false;
      _galatMuat = pesan;
    });
  }

  String? _validasiNama(String? nilai) {
    return switch (NamaDompet.validasi(nilai ?? '')) {
      KesalahanNamaDompet.kosong => AppStrings.namaDompetWajib,
      KesalahanNamaDompet.terlaluPendek => AppStrings.namaDompetMin2,
      KesalahanNamaDompet.terlaluPanjang => AppStrings.namaDompetMax40,
      null => null,
    };
  }

  Future<void> _simpan() async {
    if (_memuat || _menyimpan || _formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);
    final id = widget.id;
    final dompet = Dompet(id: id, nama: _nama.text.trim());
    try {
      if (id == null) {
        await DatabaseHelper.instance.insertDompet(dompet);
      } else if (await DatabaseHelper.instance.updateDompet(dompet) == 0) {
        if (!mounted) return;
        setState(() => _menyimpan = false);
        showErrorSnackbar(context, AppStrings.dompetTidakDitemukan);
        return;
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      showErrorSnackbar(context, AppStrings.gagalMenyimpanDompet);
      return;
    }
    if (!mounted) return;
    showSuccessSnackbar(
      context,
      id == null ? AppStrings.dompetDisimpan : AppStrings.dompetDiperbarui,
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final galatMuat = _galatMuat;
    return PopScope<bool>(
      canPop: !_menyimpan,
      child: Scaffold(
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
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(
                        title: widget.id == null
                            ? AppStrings.tambahDompet
                            : AppStrings.ubahDompet,
                        showBack: true,
                        backEnabled: !_menyimpan,
                      ),
                      const SizedBox(height: AppSpacing.s28),
                      Expanded(
                        child: _memuat
                            ? const Center(child: CircularProgressIndicator())
                            : galatMuat != null
                            ? Center(
                                child: Text(
                                  galatMuat,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AppTextField(
                                      identifier: 'dompet_nama',
                                      controller: _nama,
                                      enabled: !_menyimpan,
                                      label: AppStrings.namaDompet,
                                      hint: AppStrings.hintNamaDompet,
                                      textInputAction: TextInputAction.done,
                                      validator: _validasiNama,
                                    ),
                                    if (widget.id != null) ...[
                                      const SizedBox(height: AppSpacing.s24),
                                      AppTextField(
                                        identifier: 'dompet_saldo',
                                        controller: _saldo,
                                        readOnly: true,
                                        label: AppStrings.saldoSaatIni,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                      ),
                      if (!_memuat && galatMuat == null) ...[
                        const SizedBox(height: AppSpacing.s28),
                        AppButton(
                          label: widget.id == null
                              ? AppStrings.simpan
                              : AppStrings.simpanPerubahan,
                          isLoading: _menyimpan,
                          onPressed: _simpan,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
