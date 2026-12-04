import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/domain/value_objects/nama_kategori.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/widgets/app_back_button.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:dompet_mahasiswa/widgets/app_jenis_field.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:dompet_mahasiswa/widgets/icon_tile.dart';
import 'package:dompet_mahasiswa/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';

class KategoriFormPage extends StatefulWidget {
  const KategoriFormPage({super.key, this.id});

  final int? id;

  @override
  State<KategoriFormPage> createState() => _KategoriFormPageState();
}

class _KategoriFormPageState extends State<KategoriFormPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  JenisKategori? _type;
  late bool _loading = widget.id != null;
  bool _saving = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final category = await DatabaseHelper.instance.getKategoriById(
        widget.id!,
      );
      if (!mounted) return;
      if (category == null) {
        _leaveMissing();
        return;
      }
      _name.text = category.nama;
      _type = JenisKategori.parse(category.jenis);
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      _leaveMissing();
    }
  }

  void _leaveMissing() {
    showErrorSnackbar(context, AppStrings.kategoriTidakDitemukan);
    Navigator.pop(context);
  }

  Future<void> _save() async {
    if (_saving || _deleting || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final id = widget.id;
    final category = Kategori(
      id: id,
      nama: _name.text.trim(),
      jenis: _type!.value,
    );
    try {
      final database = DatabaseHelper.instance;
      if (id == null) {
        await database.insertKategori(category);
      } else {
        await database.updateKategori(category);
      }
      if (!mounted) return;
      showSuccessSnackbar(
        context,
        id == null
            ? AppStrings.kategoriDisimpan
            : AppStrings.kategoriDiperbarui,
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackbar(context, AppStrings.gagalMenyimpanKategori);
    }
  }

  Future<void> _delete() async {
    final id = widget.id;
    if (id == null || _deleting || _saving) return;
    setState(() => _deleting = true);
    try {
      final confirmed = await ConfirmDialog.show(
        context,
        title: AppStrings.hapusKategoriJudul,
        message: AppStrings.konfirmasiHapusKategori(_name.text.trim()),
        confirmLabel: AppStrings.hapus,
        cancelLabel: AppStrings.batal,
        isDanger: true,
      );
      if (!mounted || !confirmed) return;
      final database = DatabaseHelper.instance;
      if (await database.isKategoriUsedInTransaksi(id)) {
        if (mounted) await _tidakBisaDihapus();
        return;
      }
      try {
        await database.deleteKategori(id);
      } catch (_) {
        if (!await database.isKategoriUsedInTransaksi(id)) rethrow;
        if (mounted) await _tidakBisaDihapus();
        return;
      }
      if (!mounted) return;
      showSuccessSnackbar(context, AppStrings.kategoriDihapus);
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        showErrorSnackbar(context, AppStrings.gagalMenghapusKategori);
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _tidakBisaDihapus() {
    return ConfirmDialog.show(
      context,
      title: AppStrings.kategoriTidakBisaDihapusJudul,
      message: AppStrings.kategoriTidakBisaDihapus,
      variant: ConfirmDialogVariant.info,
    );
  }

  String? _validateName(String? value) {
    return switch (NamaKategori.validasi(value ?? '')) {
      KesalahanNamaKategori.kosong => AppStrings.namaKategoriWajib,
      KesalahanNamaKategori.terlaluPendek => AppStrings.namaKategoriMin2,
      KesalahanNamaKategori.terlaluPanjang => AppStrings.namaKategoriMax40,
      null => null,
    };
  }

  Widget _headerTambah() {
    return AppPageHeader(
      title: AppStrings.tambahKategori,
      showBack: true,
      backEnabled: !_saving,
    );
  }

  Widget _headerUbah() {
    return SizedBox(
      height: AppSpacing.s24,
      child: Row(
        children: [
          AppBackButton(enabled: !_saving && !_deleting),
          Expanded(
            child: Text(
              AppStrings.ubahKategori,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading19,
            ),
          ),
          Semantics(
            identifier: 'kategori_hapus',
            button: true,
            child: AppIconButton(
              variant: IconTileVariant.delete,
              onPressed: _saving || _deleting ? null : _delete,
            ),
          ),
        ],
      ),
    );
  }

  String? _validateType(JenisKategori? value) {
    if (value == null) return AppStrings.jenisKategoriWajib;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.id != null;
    return PopScope(
      canPop: !_saving,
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
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            editing ? _headerUbah() : _headerTambah(),
                            const SizedBox(height: AppSpacing.s28),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AppTextField(
                                      identifier: 'kategori_nama',
                                      label: AppStrings.namaKategori,
                                      hint: AppStrings.hintNamaKategori,
                                      controller: _name,
                                      enabled: !_saving,
                                      validator: _validateName,
                                    ),
                                    const SizedBox(height: AppSpacing.s24),
                                    AppJenisField(
                                      label: AppStrings.jenisKategori,
                                      value: _type,
                                      enabled: !_saving,
                                      validator: _validateType,
                                      onChanged: (type) {
                                        setState(() => _type = type);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s28),
                            AppButton(
                              label: AppStrings.simpan,
                              isLoading: _saving,
                              onPressed: _deleting ? null : _save,
                            ),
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
