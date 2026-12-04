import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/entities/transaksi_item.dart';
import 'package:dompet_mahasiswa/pages/transaksi_form_page.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/date_format.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/widgets/app_filter_chip.dart';
import 'package:dompet_mahasiswa/widgets/category_card.dart';
import 'package:dompet_mahasiswa/widgets/confirm_dialog.dart';
import 'package:dompet_mahasiswa/widgets/empty_state.dart';
import 'package:dompet_mahasiswa/widgets/periode_chips.dart';
import 'package:dompet_mahasiswa/widgets/periode_menu.dart';
import 'package:dompet_mahasiswa/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Daftar transaksi terbaru, dengan filter bulan dan kategori.
///
/// Angka dan urutan datang dari [DatabaseHelper.getAllTransaksi].
/// Halaman tidak menjumlah saldo.
class RiwayatPage extends StatefulWidget {
  const RiwayatPage({
    super.key,
    this.isActive = true,
    this.onOpenWallets,
    this.onOpenCategories,
  });

  /// False saat tab lain yang sedang tampil. Data dimuat ulang
  /// ketika nilai ini berubah dari false menjadi true.
  final bool isActive;

  final VoidCallback? onOpenWallets;
  final VoidCallback? onOpenCategories;

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final _database = DatabaseHelper.instance;
  final _monthScroll = ScrollController();

  List<Kategori> _categories = [];
  List<TransaksiItem> _all = [];
  List<TransaksiItem> _visible = [];

  /// Null berarti semua bulan. Default-nya bulan berjalan.
  String? _month = toYearMonth(DateTime.now());
  int? _categoryId;
  Periode _periode = Periode.bulanan;

  bool _loading = true;
  bool _failed = false;
  bool _deleting = false;
  bool _menuOpen = false;
  int _generation = 0;
  String? _revealedMonth;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _load();
  }

  @override
  void dispose() {
    _monthScroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant RiwayatPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isActive) _load();
      });
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    if (_failed && mounted) {
      setState(() {
        _failed = false;
        _loading = _all.isEmpty && _categories.isEmpty;
      });
    }
    try {
      final categories = await _database.getAllKategori();
      final all = await _database.getAllTransaksi();
      final visible = await _database.getAllTransaksi(
        bulan: _month,
        kategoriId: _categoryId,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _categories = categories;
        _all = all;
        _visible = visible;
        _loading = false;
        _failed = false;
      });
      _revealSelectedMonth();
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
      showErrorSnackbar(context, AppStrings.gagalMemuatRiwayat);
    }
  }

  Future<void> _openForm({int? id}) async {
    if (_deleting) return;
    setState(() => _menuOpen = false);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TransaksiFormPage(
          id: id,
          onOpenWallets: widget.onOpenWallets,
          onOpenCategories: widget.onOpenCategories,
        ),
      ),
    );
    if (mounted && saved == true) {
      await _load();
    }
  }

  Future<void> _delete(TransaksiItem item) async {
    final id = item.id;
    if (id == null || _deleting) return;
    setState(() {
      _deleting = true;
      _menuOpen = false;
    });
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
      await _load();
      if (!mounted || _failed) return;
      showSuccessSnackbar(context, AppStrings.transaksiDihapus);
    } catch (_) {
      if (mounted) {
        showErrorSnackbar(context, AppStrings.gagalMenghapusTransaksi);
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _selectMonth(String? month) {
    if (_deleting || _month == month) return;
    setState(() => _month = month);
    _revealSelectedMonth();
    _load();
  }

  void _revealSelectedMonth() {
    final month = _month;
    if (month == null || _revealedMonth == month) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_monthScroll.hasClients || _month != month) return;
      final months = _monthIds([
        for (final item in _all)
          if (item.tanggal.length >= 7) item.tanggal.substring(0, 7),
      ]);
      final index = months.indexOf(month);
      if (index < 0) return;
      const stride = PeriodeChips.monthWidth + AppSpacing.s12;
      final position = _monthScroll.position;
      final centered =
          index * stride -
          (position.viewportDimension - PeriodeChips.monthWidth) / 2;
      position.jumpTo(centered.clamp(0.0, position.maxScrollExtent));
      _revealedMonth = month;
    });
  }

  void _selectCategory(int? categoryId) {
    if (_deleting || _categoryId == categoryId) return;
    setState(() => _categoryId = categoryId);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return const SizedBox.shrink();
    }
    return TickerMode(
      enabled: true,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(AppStrings.riwayat),
          actions: [
            TextButton(
              onPressed: _deleting ? null : () => _openForm(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
                minimumSize: const Size(AppSpacing.s24, AppSpacing.s24),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                AppStrings.tambah,
                style: AppTextStyles.bodyStrong.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            Semantics(
              identifier: 'riwayat_filter',
              button: true,
              child: IconButton(
                tooltip: AppStrings.pilihPeriode,
                onPressed: () => setState(() => _menuOpen = !_menuOpen),
                icon: const Icon(Icons.tune, color: AppColors.text),
              ),
            ),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.kategoriBackground, fit: BoxFit.cover),
            _content(),
            if (_menuOpen) ...[
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _menuOpen = false),
                  behavior: HitTestBehavior.translucent,
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                top: AppSpacing.s8,
                right: AppSpacing.s22,
                child: PeriodeMenu(
                  selected: _periode,
                  onSelected: (periode) {
                    setState(() {
                      _periode = periode;
                      _menuOpen = false;
                    });
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _content() {
    if (_loading && _all.isEmpty && _categories.isEmpty && !_failed) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _filters(),
        Expanded(child: _listArea()),
      ],
    );
  }

  Widget _filters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s22,
        AppSpacing.s16,
        AppSpacing.s22,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _monthFilter(),
          const SizedBox(height: AppSpacing.s28),
          _categoryFilter(),
        ],
      ),
    );
  }

  Widget _monthFilter() {
    final counts = <String, int>{};
    for (final item in _all) {
      if (item.tanggal.length < 7) continue;
      final month = item.tanggal.substring(0, 7);
      counts[month] = (counts[month] ?? 0) + 1;
    }
    final months = _monthIds(counts.keys);
    return Row(
      key: const Key('riwayat-bulan'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: PeriodeChips(
            controller: _monthScroll,
            periode: _periode,
            selectedId: _month,
            onSelected: _deleting ? null : _selectMonth,
            items: [
              for (final id in months)
                PeriodeChipData(
                  id: id,
                  top: id.substring(0, 4),
                  main: _shortMonth(id),
                  bottom: AppStrings.jumlahTransaksi(counts[id] ?? 0),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        AppFilterChip(
          label: AppStrings.semuaBulan,
          selected: _month == null,
          onSelected: _deleting ? null : () => _selectMonth(null),
        ),
      ],
    );
  }

  Widget _categoryFilter() {
    return AppFilterChipBar<int?>(
      key: const Key('riwayat-kategori'),
      selected: _categoryId,
      onSelected: _deleting ? null : _selectCategory,
      options: [
        const AppFilterOption<int?>(value: null, label: AppStrings.semua),
        for (final category in _categories)
          if (category.id != null)
            AppFilterOption<int?>(value: category.id, label: category.nama),
      ],
    );
  }

  Widget _listArea() {
    if (_failed) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.gagalMemuatRiwayat,
        actionLabel: AppStrings.cobaLagi,
        onAction: _load,
      );
    }
    if (_all.isEmpty) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.belumAdaTransaksi,
        message: AppStrings.pesanBelumAdaTransaksi,
        actionLabel: AppStrings.tambahTransaksi,
        onAction: _deleting ? null : () => _openForm(),
      );
    }
    if (_visible.isEmpty) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.tidakAdaTransaksi,
        message: AppStrings.tidakAdaTransaksiFilter,
        actionLabel: AppStrings.tambahTransaksi,
        onAction: _deleting ? null : () => _openForm(),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s22,
        AppSpacing.s28,
        AppSpacing.s22,
        AppSpacing.s16,
      ),
      itemCount: _visible.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.s16),
      itemBuilder: (context, index) {
        return Align(
          alignment: Alignment.center,
          child: _card(_visible[index]),
        );
      },
    );
  }

  Widget _card(TransaksiItem item) {
    final style = CategoryCardStyle.forCategory(
      item.namaKategori,
      item.jenisKategori,
    );
    return TransactionCard(
      key: ValueKey(item.id),
      jenis: item.jenisKategori,
      title: item.namaKategori,
      subtitle: AppStrings.dompetDanCatatan(item.namaDompet, item.catatan),
      dateLabel: _dateLabel(item.tanggal),
      jumlah: item.jumlah,
      icon: SvgPicture.asset(
        style.asset,
        colorFilter: ColorFilter.mode(style.foreground, BlendMode.srcIn),
      ),
      onTap: _deleting ? null : () => _openForm(id: item.id),
      onDelete: () => _delete(item),
      deleteIdentifier: 'riwayat_hapus',
    );
  }
}

List<String> _monthIds(Iterable<String> fromData) {
  final now = DateTime.now();
  final ids = <String>{
    for (var offset = -2; offset <= 2; offset++)
      toYearMonth(DateTime(now.year, now.month + offset)),
    ...fromData,
  };
  final sorted = ids.toList()..sort();
  return sorted;
}

String _shortMonth(String yearMonth) {
  final year = int.parse(yearMonth.substring(0, 4));
  final month = int.parse(yearMonth.substring(5, 7));
  final label = formatBulanTahunPendek(DateTime(year, month));
  final space = label.indexOf(' ');
  return space < 0 ? label : label.substring(0, space);
}

String _dateLabel(String iso) {
  final date = parseIsoDate(iso);
  if (date == null) return iso;
  final text = formatTanggal(date);
  if (date == DateUtils.dateOnly(DateTime.now())) {
    return AppStrings.tanggalHariIni(text);
  }
  return text;
}
