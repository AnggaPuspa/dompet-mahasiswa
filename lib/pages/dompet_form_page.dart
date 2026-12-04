import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/dompet.dart';
import 'package:dompet_mahasiswa/domain/value_objects/nama_dompet.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/widgets/app_back_button.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:dompet_mahasiswa/widgets/confirm_dialog.dart';
import 'package:dompet_mahasiswa/widgets/icon_tile.dart';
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
  bool _menghapus = false;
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
    if (_memuat ||
        _menyimpan ||
        _menghapus ||
        _formKey.currentState?.validate() != true) {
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

  Future<void> _hapus() async {
    final id = widget.id;
    if (id == null || _menghapus || _menyimpan || _memuat) return;
    setState(() => _menghapus = true);
    try {
      final konfirmasi = await ConfirmDialog.show(
        context,
        title: AppStrings.hapusDompetJudul,
        message: AppStrings.konfirmasiHapusDompet(_nama.text.trim()),
        confirmLabel: AppStrings.hapus,
        cancelLabel: AppStrings.batal,
        isDanger: true,
      );
      if (!mounted || !konfirmasi) return;

      final database = DatabaseHelper.instance;
      if (await database.isDompetUsedInTransaksi(id)) {
        if (mounted) await _tidakBisaDihapus();
        return;
      }
      if (!mounted) return;

      final jumlah = await database.deleteDompet(id);
      if (!mounted) return;
      if (jumlah > 0) {
        showSuccessSnackbar(context, AppStrings.dompetDihapus);
        Navigator.pop(context, true);
      } else {
        showErrorSnackbar(context, AppStrings.gagalMenghapusDompet);
      }
    } catch (_) {
      if (mounted) showErrorSnackbar(context, AppStrings.gagalMenghapusDompet);
    } finally {
      if (mounted) setState(() => _menghapus = false);
    }
  }

  Future<void> _tidakBisaDihapus() {
    return ConfirmDialog.show(
      context,
      title: AppStrings.dompetTidakBisaDihapusJudul,
      message: AppStrings.dompetTidakBisaDihapus,
      variant: ConfirmDialogVariant.info,
    );
  }

  Widget _headerTambah() {
    return AppPageHeader(
      title: AppStrings.tambahDompet,
      showBack: true,
      backEnabled: !_menyimpan,
    );
  }

  Widget _headerUbah() {
    final sibuk = _menyimpan || _menghapus || _memuat;
    return SizedBox(
      height: AppSpacing.s24,
      child: Row(
        children: [
          AppBackButton(enabled: !sibuk),
          Expanded(
            child: Text(
              AppStrings.ubahDompet,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading19,
            ),
          ),
          Semantics(
            identifier: 'dompet_hapus',
            button: true,
            child: AppIconButton(
              variant: IconTileVariant.delete,
              onPressed: sibuk ? null : _hapus,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final galatMuat = _galatMuat;
    final mengubah = widget.id != null;
    return PopScope<bool>(
      canPop: !_menyimpan && !_menghapus,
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
                      mengubah ? _headerUbah() : _headerTambah(),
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
                                    if (mengubah) ...[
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
                          label: mengubah
                              ? AppStrings.simpanPerubahan
                              : AppStrings.simpan,
                          isLoading: _menyimpan,
                          onPressed: _menghapus ? null : _simpan,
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
