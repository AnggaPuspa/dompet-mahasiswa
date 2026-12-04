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
import 'package:dompet_mahasiswa/widgets/confirm_dialog.dart';
import 'package:dompet_mahasiswa/widgets/app_dropdown_form_field.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/app_text_field.dart';
import 'package:dompet_mahasiswa/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TransaksiFormPage extends StatefulWidget {
  const TransaksiFormPage({
    super.key,
    this.id,
    this.onOpenWallets,
    this.onOpenCategories,
  });

  final int? id;
  final VoidCallback? onOpenWallets;
  final VoidCallback? onOpenCategories;

  @override
  State<TransaksiFormPage> createState() => _TransaksiFormPageState();
}

class _TransaksiFormPageState extends State<TransaksiFormPage> {
  final _form = GlobalKey<FormState>();
  String? _balanceError;

  String? _validateAmount(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return AppStrings.jumlahWajib;
    final amount = parseRupiah(input);
    if (amount == null) {
      if (RegExp(r'^-?[0-9]+$').hasMatch(input)) {
        final nilai = int.parse(input);
        if (nilai <= 0) return AppStrings.jumlahHarusLebihDari0;
      }
      return AppStrings.jumlahHarusAngka;
    }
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
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loadFailed) {
      setState(() {
        _loading = true;
        _loadFailed = false;
      });
    }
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
        _amount.text = formatRupiah(previous.jumlah);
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
    final amount = parseRupiah(_amount.text);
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

  Future<void> _delete() async {
    final id = widget.id;
    if (id == null || _deleting || _saving) return;
    setState(() => _deleting = true);
    try {
      final confirmed = await ConfirmDialog.show(
        context,
        title: AppStrings.hapusTransaksiJudul,
        message: AppStrings.hapusTransaksiPesan,
        confirmLabel: AppStrings.hapus,
        isDanger: true,
      );
      if (!mounted || !confirmed) return;
      await _database.deleteTransaksi(id);
      if (!mounted) return;
      showSuccessSnackbar(context, AppStrings.transaksiDihapus);
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        showErrorSnackbar(context, AppStrings.gagalMenghapusTransaksi);
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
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
                      Expanded(child: _buildContent()),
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

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadFailed) {
      return EmptyState(
        title: AppStrings.gagalMemuatFormTransaksi,
        actionLabel: AppStrings.cobaLagi,
        onAction: _load,
      );
    }
    if (_wallets.isEmpty || _categories.isEmpty) {
      final needsWallet = _wallets.isEmpty;
      final openDestination = needsWallet
          ? widget.onOpenWallets
          : widget.onOpenCategories;
      return EmptyState(
        title: AppStrings.belumBisaCatatTransaksi,
        message: AppStrings.prasyaratCatatTransaksi,
        actionLabel: needsWallet ? AppStrings.dompet : AppStrings.kategori,
        onAction: openDestination == null
            ? null
            : () {
                Navigator.pop(context);
                openDestination();
              },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  validator: (value) =>
                      value == null ? AppStrings.dompetWajib : null,
                  icon: SvgPicture.asset(AppAssets.transaksiDompet),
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
                  validator: (value) =>
                      value == null ? AppStrings.kategoriWajib : null,
                  icon: SvgPicture.asset(AppAssets.transaksiKategori),
                ),
                const SizedBox(height: AppSpacing.s24),
                AppTextField(
                  label: AppStrings.jumlahRupiah,
                  controller: _amount,
                  enabled: !_saving,
                  hint: AppStrings.hintJumlahTransaksi,
                  keyboardType: TextInputType.number,
                  inputFormatters: rupiahInputFormatters,
                  validator: _validateAmount,
                  onChanged: (_) => _balanceError = null,
                ),
                const SizedBox(height: AppSpacing.s24),
                AppTextField(
                  label: AppStrings.tanggal,
                  controller: _dateController,
                  enabled: !_saving,
                  readOnly: true,
                  validator: (value) => value == null || value.isEmpty
                      ? AppStrings.tanggalWajib
                      : null,
                  onTap: _saving ? null : _pickDate,
                  prefixIcon: SvgPicture.asset(AppAssets.transaksiTanggal),
                  suffixIcon: GestureDetector(
                    onTap: _saving ? null : _pickDate,
                    child: SizedBox.square(
                      dimension: AppSpacing.s24,
                      child: Center(
                        child: SvgPicture.asset(AppAssets.transaksiDropdown),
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
                  validator: (value) => (value?.characters.length ?? 0) > 200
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
          onPressed: _deleting ? null : _submit,
        ),
        if (widget.id != null) ...[
          const SizedBox(height: AppSpacing.s12),
          Semantics(
            identifier: 'transaksi_hapus',
            button: true,
            child: AppButton(
              key: const Key('transaksi_hapus'),
              label: AppStrings.hapus,
              variant: AppButtonVariant.textDanger,
              isLoading: _deleting,
              onPressed: _saving ? null : _delete,
            ),
          ),
        ],
      ],
    );
  }
}
