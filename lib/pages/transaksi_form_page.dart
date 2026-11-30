import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/transaksi.dart';
import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/date_format.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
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
  String? _balanceError;
  static final _integer = RegExp(r'^-?[0-9]+$');

  String? _validateAmount(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return AppStrings.jumlahWajib;
    final amount = _integer.hasMatch(input) ? int.tryParse(input) : null;
    if (amount == null) return AppStrings.jumlahHarusAngka;
    if (amount <= 0) return AppStrings.jumlahHarusLebihDari0;
    return _balanceError;
  }

  final _database = DatabaseHelper.instance;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  Map<int, String> _wallets = {};
  Map<int, String> _categories = {};
  int? _walletId;
  int? _categoryId;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final wallets = await _database.getAllDompet();
      final categories = await _database.getAllKategori();
      final id = widget.id;
      final previous = id == null ? null : await _database.getTransaksiById(id);
      if (!mounted) return;
      if (id != null && previous == null) {
        throw StateError('Transaksi $id tidak ditemukan');
      }
      if (previous != null) {
        final date = parseIsoDate(previous.tanggal);
        if (date == null) throw FormatException(previous.tanggal);
        _date = date;
        _dateController.text = formatTanggal(date);
        _amount.text = previous.jumlah.toString();
        _note.text = previous.catatan ?? '';
      }
      setState(() {
        _wallets = {for (final wallet in wallets) ?wallet.id: wallet.nama};
        _categories = {
          for (final category in categories)
            ?category.id: AppStrings.opsiKategoriTransaksi(
              category.nama,
              category.jenis,
            ),
        };
        _walletId = previous?.dompetId;
        _categoryId = previous?.kategoriId;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
      showErrorSnackbar(context, AppStrings.gagalMemuatFormTransaksi);
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    _balanceError = null;
    if (_form.currentState?.validate() != true) return;
    final walletId = _walletId;
    final categoryId = _categoryId;
    final amount = int.tryParse(_amount.text.trim());
    if (walletId == null || categoryId == null || amount == null) return;
    final id = widget.id;
    final note = _note.text.trim();
    final transaction = Transaksi(
      id: id,
      dompetId: walletId,
      kategoriId: categoryId,
      jumlah: amount,
      tanggal: toIsoDate(_date),
      catatan: note.isEmpty ? null : note,
    );

    setState(() => _saving = true);
    try {
      final category = await _database.getKategoriById(categoryId);
      if (category == null) {
        throw StateError('Kategori $categoryId tidak ditemukan');
      }
      if (JenisKategori.parse(category.jenis) == JenisKategori.pengeluaran) {
        var balance = await _database.getSaldoDompet(walletId);
        if (id != null) {
          final previous = await _database.getTransaksiById(id);
          if (previous == null) {
            throw StateError('Transaksi $id tidak ditemukan');
          }
          if (previous.dompetId == walletId) {
            final oldCategory = await _database.getKategoriById(
              previous.kategoriId,
            );
            if (oldCategory == null) {
              throw StateError('Kategori lama tidak ditemukan');
            }
            balance +=
                JenisKategori.parse(oldCategory.jenis) ==
                    JenisKategori.pengeluaran
                ? previous.jumlah
                : -previous.jumlah;
          }
        }
        if (!mounted) return;
        if (amount > balance) {
          _balanceError = AppStrings.saldoDompetTidakCukup(
            formatRupiah(balance),
          );
          _form.currentState?.validate();
          return;
        }
      }
      if (!mounted) return;
      if (id == null) {
        await _database.insertTransaksi(transaction);
      } else if (await _database.updateTransaksi(transaction) != 1) {
        throw StateError('Transaksi $id tidak ditemukan');
      }
      if (!mounted) return;
      showSuccessSnackbar(
        context,
        id == null
            ? AppStrings.transaksiDisimpan
            : AppStrings.transaksiDiperbarui,
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        showErrorSnackbar(context, AppStrings.gagalMenyimpanTransaksi);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _clearBalanceError() {
    if (_balanceError == null) return;
    _balanceError = null;
    _form.currentState?.validate();
  }

  late DateTime _date = DateUtils.dateOnly(DateTime.now());
  late final _dateController = TextEditingController(
    text: formatTanggal(_date),
  );

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year < 1900 ? _date.year : 1900),
      lastDate: DateTime(_date.year > 9999 ? _date.year : 9999, 12, 31),
    );
    if (!mounted || date == null) return;
    _date = date;
    _dateController.text = formatTanggal(date);
  }

  @override
  Widget build(BuildContext context) {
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
                        backEnabled: !_saving,
                      ),
                      const SizedBox(height: AppSpacing.s28),
                      Expanded(
                        child: _loading
                            ? const Center(child: CircularProgressIndicator())
                            : _loadFailed
                            ? const Center(
                                child: Text(
                                  AppStrings.gagalMemuatFormTransaksi,
                                ),
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AppDropdownFormField<int>(
                                      label: AppStrings.dompet,
                                      options: _wallets,
                                      initialValue: _walletId,
                                      onChanged: _saving
                                          ? null
                                          : (value) {
                                              _walletId = value;
                                              _clearBalanceError();
                                            },
                                      validator: (value) => value == null
                                          ? AppStrings.dompetWajib
                                          : null,
                                      icon: SvgPicture.asset(
                                        AppAssets.transaksiDompet,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s24),
                                    AppDropdownFormField<int>(
                                      label: AppStrings.kategori,
                                      options: _categories,
                                      initialValue: _categoryId,
                                      onChanged: _saving
                                          ? null
                                          : (value) {
                                              _categoryId = value;
                                              _clearBalanceError();
                                            },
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
                                      controller: _amount,
                                      enabled: !_saving,
                                      hint: AppStrings.hintJumlahTransaksi,
                                      keyboardType: TextInputType.number,
                                      validator: _validateAmount,
                                      onChanged: (_) => _balanceError = null,
                                    ),
                                    const SizedBox(height: AppSpacing.s24),
                                    AppTextField(
                                      label: AppStrings.tanggal,
                                      controller: _dateController,
                                      enabled: !_saving,
                                      readOnly: true,
                                      validator: (value) =>
                                          value == null || value.isEmpty
                                          ? AppStrings.tanggalWajib
                                          : null,
                                      onTap: _saving ? null : _pickDate,
                                      prefixIcon: SvgPicture.asset(
                                        AppAssets.transaksiTanggal,
                                      ),
                                      suffixIcon: GestureDetector(
                                        onTap: _saving ? null : _pickDate,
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
                                      controller: _note,
                                      enabled: !_saving,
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
                        isLoading: _saving,
                        onPressed: _loading || _loadFailed ? null : _submit,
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
