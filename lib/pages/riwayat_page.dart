import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/entities/transaksi_item.dart';
import 'package:dompet_mahasiswa/pages/transaksi_form_page.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/date_format.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/widgets/app_filter_chip.dart';
import 'package:dompet_mahasiswa/widgets/category_card.dart';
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

  /// Id periode terpilih: `yyyy-MM`, kunci minggu (Senin ISO), atau tahun.
  String? _periodeId = toYearMonth(DateTime.now());
  int? _categoryId;
  Periode _periode = Periode.bulanan;

  bool _loading = true;
  bool _failed = false;
  bool _menuOpen = false;
  int _generation = 0;
  String? _revealedPeriode;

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
      if (!mounted || generation != _generation) return;
      setState(() {
        _categories = categories;
        _all = all;
        _visible = _filtered(all);
        _loading = false;
        _failed = false;
      });
      _revealSelectedPeriode();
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

  void _changePeriode(Periode periode) {
    if (_periode == periode) {
      setState(() => _menuOpen = false);
      return;
    }
    setState(() {
      _periode = periode;
      _menuOpen = false;
      _periodeId = _defaultPeriodeId(periode);
      _revealedPeriode = null;
      _visible = _filtered(_all);
    });
    _revealSelectedPeriode();
  }

  void _selectPeriode(String? id) {
    if (_periodeId == id) return;
    setState(() {
      _periodeId = id;
      _visible = _filtered(_all);
    });
    _revealSelectedPeriode();
  }

  void _revealSelectedPeriode() {
    final id = _periodeId;
    if (id == null || _revealedPeriode == id) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_monthScroll.hasClients || _periodeId != id) return;
      final ids = _periodeIds(_datesFromAll());
      final index = ids.indexOf(id);
      if (index < 0) return;
      final chipWidth = switch (_periode) {
        Periode.bulanan => PeriodeChips.monthWidth,
        Periode.mingguan || Periode.tahunan => PeriodeChips.squareExtent,
      };
      final stride = chipWidth + AppSpacing.s12;
      final position = _monthScroll.position;
      final centered =
          index * stride - (position.viewportDimension - chipWidth) / 2;
      position.jumpTo(centered.clamp(0.0, position.maxScrollExtent));
      _revealedPeriode = id;
    });
  }

  void _selectCategory(int? categoryId) {
    if (_categoryId == categoryId) return;
    setState(() {
      _categoryId = categoryId;
      _visible = _filtered(_all);
    });
  }

  List<TransaksiItem> _filtered(List<TransaksiItem> source) {
    return [
      for (final item in source)
        if (_matchesCategory(item) && _matchesPeriode(item)) item,
    ];
  }

  bool _matchesCategory(TransaksiItem item) {
    return _categoryId == null || item.kategoriId == _categoryId;
  }

  bool _matchesPeriode(TransaksiItem item) {
    final id = _periodeId;
    if (id == null) return true;
    final date = parseIsoDate(item.tanggal);
    if (date == null) return false;
    return switch (_periode) {
      Periode.bulanan => toYearMonth(date) == id,
      Periode.tahunan => date.year.toString() == id,
      Periode.mingguan => toWeekKey(date) == id,
    };
  }

  Iterable<DateTime> _datesFromAll() sync* {
    for (final item in _all) {
      final date = parseIsoDate(item.tanggal);
      if (date != null) yield date;
    }
  }

  List<String> _periodeIds(Iterable<DateTime> fromData) {
    final now = DateTime.now();
    final ids = <String>{};
    switch (_periode) {
      case Periode.bulanan:
        for (var offset = -2; offset <= 2; offset++) {
          ids.add(toYearMonth(DateTime(now.year, now.month + offset)));
        }
        for (final date in fromData) {
          ids.add(toYearMonth(date));
        }
      case Periode.tahunan:
        for (var year = now.year - 1; year <= now.year + 1; year++) {
          ids.add(year.toString());
        }
        for (final date in fromData) {
          ids.add(date.year.toString());
        }
      case Periode.mingguan:
        for (var offset = -3; offset <= 3; offset++) {
          ids.add(toWeekKey(now.subtract(Duration(days: offset * 7))));
        }
        for (final date in fromData) {
          ids.add(toWeekKey(date));
        }
    }
    return ids.toList()..sort();
  }

  String? _periodeTop(String id) {
    return switch (_periode) {
      Periode.bulanan => id.substring(0, 4),
      Periode.tahunan => null,
      Periode.mingguan => _weekTopLabel(id),
    };
  }

  String _periodeMain(String id) {
    return switch (_periode) {
      Periode.bulanan => _shortMonth(id),
      Periode.tahunan => id,
      Periode.mingguan => _weekMainLabel(id),
    };
  }

  String? _weekTopLabel(String weekKey) {
    final start = parseIsoDate(weekKey);
    if (start == null) return null;
    return formatBulanTahunPendek(start);
  }

  String _weekMainLabel(String weekKey) {
    final start = parseIsoDate(weekKey);
    if (start == null) return weekKey;
    final end = start.add(const Duration(days: 6));
    if (start.month == end.month) {
      return '${start.day}–${end.day}';
    }
    final label = formatBulanTahunPendek(start);
    final space = label.indexOf(' ');
    final month = space < 0 ? label : label.substring(0, space);
    return '${start.day} $month';
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      return const SizedBox.shrink();
    }
    final menuTop =
        MediaQuery.paddingOf(context).top +
        AppSpacing.s28 +
        AppSpacing.s24 +
        AppSpacing.s8;

    return TickerMode(
      enabled: true,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppAssets.kategoriBackground, fit: BoxFit.cover),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s22,
                  AppSpacing.s28,
                  AppSpacing.s22,
                  AppSpacing.s28,
                ),
                child: _content(),
              ),
            ),
            if (_menuOpen) ...[
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _menuOpen = false),
                  behavior: HitTestBehavior.translucent,
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                top: menuTop,
                right: AppSpacing.s22,
                child: PeriodeMenu(
                  selected: _periode,
                  onSelected: _changePeriode,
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
        _header(),
        const SizedBox(height: AppSpacing.s28),
        _periodeFilter(),
        const SizedBox(height: AppSpacing.s28),
        _categoryFilter(),
        const SizedBox(height: AppSpacing.s28),
        Expanded(child: _listArea()),
      ],
    );
  }

  Widget _header() {
    return SizedBox(
      height: AppSpacing.s24,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.s24, height: AppSpacing.s24),
          Expanded(
            child: Text(
              AppStrings.riwayatTransaksi,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading19,
            ),
          ),
          Semantics(
            identifier: 'riwayat_filter',
            button: true,
            child: Tooltip(
              message: AppStrings.pilihPeriode,
              child: SizedBox(
                width: AppSpacing.s24,
                height: AppSpacing.s24,
                child: OverflowBox(
                  minWidth: 48,
                  maxWidth: 48,
                  minHeight: 48,
                  maxHeight: 48,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => setState(() => _menuOpen = !_menuOpen),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: SvgPicture.asset(
                            AppAssets.riwayatFilter,
                            width: AppSpacing.s24,
                            height: AppSpacing.s24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodeFilter() {
    final counts = <String, int>{};
    for (final date in _datesFromAll()) {
      final id = switch (_periode) {
        Periode.bulanan => toYearMonth(date),
        Periode.tahunan => date.year.toString(),
        Periode.mingguan => toWeekKey(date),
      };
      counts[id] = (counts[id] ?? 0) + 1;
    }
    final ids = _periodeIds(_datesFromAll());
    return PeriodeChips(
      key: const Key('riwayat-bulan'),
      controller: _monthScroll,
      periode: _periode,
      selectedId: _periodeId,
      onSelected: _selectPeriode,
      items: [
        for (final id in ids)
          PeriodeChipData(
            id: id,
            top: _periodeTop(id),
            main: _periodeMain(id),
            bottom: AppStrings.jumlahTransaksi(counts[id] ?? 0),
          ),
      ],
    );
  }

  Widget _categoryFilter() {
    return AppFilterChipBar<int?>(
      key: const Key('riwayat-kategori'),
      selected: _categoryId,
      onSelected: _selectCategory,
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
      return const EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.belumAdaTransaksi,
        message: AppStrings.pesanBelumAdaTransaksi,
      );
    }
    if (_visible.isEmpty) {
      return const EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.tidakAdaTransaksi,
        message: AppStrings.tidakAdaTransaksiFilter,
      );
    }
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: _visible.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.s16),
      itemBuilder: (context, index) => _card(_visible[index]),
    );
  }

  Widget _card(TransaksiItem item) {
    final style = CategoryCardStyle.forCategory(
      item.namaKategori,
      item.jenisKategori,
    );
    return TransactionCard(
      key: ValueKey(item.id),
      fullWidth: true,
      jenis: item.jenisKategori,
      title: item.namaKategori,
      subtitle: AppStrings.dompetDanCatatan(item.namaDompet, item.catatan),
      dateLabel: _dateLabel(item.tanggal),
      jumlah: item.jumlah,
      icon: SvgPicture.asset(
        style.asset,
        width: AppSpacing.s24,
        height: AppSpacing.s24,
        colorFilter: ColorFilter.mode(style.foreground, BlendMode.srcIn),
      ),
      onTap: () => _openForm(id: item.id),
    );
  }
}

String? _defaultPeriodeId(Periode periode) {
  final now = DateTime.now();
  return switch (periode) {
    Periode.bulanan => toYearMonth(now),
    Periode.tahunan => now.year.toString(),
    Periode.mingguan => toWeekKey(now),
  };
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
