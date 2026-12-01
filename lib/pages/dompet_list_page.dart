import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/pages/dompet_form_page.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_radius.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/currency_format.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/widgets/app_badge.dart';
import 'package:dompet_mahasiswa/widgets/app_button.dart';
import 'package:dompet_mahasiswa/widgets/app_card.dart';
import 'package:dompet_mahasiswa/widgets/app_page_header.dart';
import 'package:dompet_mahasiswa/widgets/category_card.dart';
import 'package:dompet_mahasiswa/widgets/confirm_dialog.dart';
import 'package:dompet_mahasiswa/widgets/empty_state.dart';
import 'package:dompet_mahasiswa/widgets/icon_tile.dart';
import 'package:dompet_mahasiswa/widgets/summary_card.dart';
import 'package:dompet_mahasiswa/widgets/wallet_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

typedef _BarisDompet = ({int id, String nama, int saldo, int jumlahTransaksi});

class DompetListPage extends StatefulWidget {
  const DompetListPage({super.key});

  @override
  State<DompetListPage> createState() => _DompetListPageState();
}

class _DompetListPageState extends State<DompetListPage> {
  final _database = DatabaseHelper.instance;
  List<_BarisDompet> _daftar = [];
  int _totalSaldo = 0;
  bool _memuat = true;
  bool _gagal = false;
  bool _menghapus = false;
  int _generasi = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat({bool pertahankan = false}) async {
    final generasi = ++_generasi;
    if (!pertahankan && mounted) {
      setState(() {
        _memuat = true;
        _gagal = false;
      });
    }
    try {
      final dompet = await _database.getAllDompet();
      final saldo = await _database.getSaldoSemuaDompet();
      final transaksi = await _database.getAllTransaksi();
      final total = await _database.getTotalSaldoSemuaDompet();
      final jumlah = <int, int>{};
      for (final item in transaksi) {
        jumlah[item.dompetId] = (jumlah[item.dompetId] ?? 0) + 1;
      }
      final daftar = <_BarisDompet>[];
      for (final item in dompet) {
        final id = item.id;
        if (id == null) continue;
        daftar.add((
          id: id,
          nama: item.nama,
          saldo: saldo[id] ?? 0,
          jumlahTransaksi: jumlah[id] ?? 0,
        ));
      }
      if (!mounted || generasi != _generasi) return;
      setState(() {
        _daftar = daftar;
        _totalSaldo = total;
        _memuat = false;
        _gagal = false;
      });
    } catch (_) {
      if (!mounted || generasi != _generasi) return;
      setState(() {
        _memuat = false;
        _gagal = true;
      });
    }
  }

  Future<void> _bukaForm({int? id}) async {
    final disimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => DompetFormPage(id: id)),
    );
    if (mounted && disimpan == true) {
      await _muat(pertahankan: true);
    }
  }

  Future<void> _hapus(_BarisDompet item) async {
    if (_menghapus) return;
    setState(() => _menghapus = true);

    try {
      final konfirmasi = await ConfirmDialog.show(
        context,
        title: AppStrings.hapusDompetJudul,
        message: AppStrings.konfirmasiHapusDompet(item.nama),
        confirmLabel: AppStrings.hapus,
        cancelLabel: AppStrings.batal,
        isDanger: true,
      );
      if (!mounted || !konfirmasi) return;

      if (await _database.isDompetUsedInTransaksi(item.id)) {
        if (mounted) {
          showErrorSnackbar(context, AppStrings.dompetTidakBisaDihapus);
        }
        return;
      }
      if (!mounted) return;

      final jumlah = await _database.deleteDompet(item.id);
      if (!mounted) return;
      await _muat(pertahankan: true);
      if (!mounted || _gagal) return;
      if (jumlah > 0) {
        showSuccessSnackbar(context, AppStrings.dompetDihapus);
      } else {
        showErrorSnackbar(context, AppStrings.gagalMenghapusDompet);
      }
    } catch (_) {
      if (mounted) showErrorSnackbar(context, AppStrings.gagalMenghapusDompet);
    } finally {
      if (mounted) setState(() => _menghapus = false);
    }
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
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s22,
                AppSpacing.s28,
                AppSpacing.s22,
                AppSpacing.s28,
              ),
              child: Column(
                children: [
                  const AppPageHeader(title: AppStrings.dompetSaya),
                  const SizedBox(height: AppSpacing.s24),
                  Expanded(child: _isi()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu(_BarisDompet item, int index) {
    return _KartuDompet(
      key: ValueKey(item.id),
      item: item,
      warna: WalletCardVariant.values[index % WalletCardVariant.values.length],
      margin: const EdgeInsets.only(bottom: AppSpacing.s16),
      onTap: _menghapus ? null : () => _bukaForm(id: item.id),
      onEdit: _menghapus ? null : () => _bukaForm(id: item.id),
      onDelete: _menghapus ? null : () => _hapus(item),
    );
  }

  Widget _isi() {
    if (_memuat && _daftar.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_gagal) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.gagalMemuatDompet,
        actionLabel: AppStrings.cobaLagi,
        onAction: () => _muat(),
      );
    }
    if (_daftar.isEmpty) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.belumAdaDompet,
        message: AppStrings.belumAdaDompetPesan,
        actionLabel: AppStrings.tambahDompet,
        onAction: _menghapus ? null : () => _bukaForm(),
      );
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SummaryCard(
          width: double.infinity,
          label: AppStrings.totalSaldoSemuaDompet,
          amount: formatRupiah(_totalSaldo),
          info: AppStrings.dompetAktif(_daftar.length),
          icon: SvgPicture.asset(
            AppAssets.transaksiDompet,
            colorFilter: const ColorFilter.mode(
              AppColors.accentPink,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s24),
        Row(
          children: [
            const Text(AppStrings.semuaDompet, style: AppTextStyles.heading19),
            const SizedBox(width: AppSpacing.s6),
            AppCountBadge(count: _daftar.length),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        for (var i = 0; i < _daftar.length; i++) _kartu(_daftar[i], i),
        AppButton(
          label: AppStrings.tambahDompetAksi,
          variant: AppButtonVariant.secondary,
          onPressed: _menghapus ? null : () => _bukaForm(),
        ),
      ],
    );
  }
}

class _KartuDompet extends StatelessWidget {
  const _KartuDompet({
    super.key,
    required this.item,
    required this.warna,
    required this.margin,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final _BarisDompet item;
  final WalletCardVariant warna;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _warna(warna);
    return AppCard(
      onTap: onTap,
      margin: margin,
      padding: AppSpacing.pad16,
      child: Row(
        children: [
          IconTile(
            icon: SvgPicture.asset(
              AppAssets.transaksiDompet,
              colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
            ),
            background: background,
            foreground: foreground,
            extent: CategoryCard.tileExtent,
            glyphSize: AppSpacing.s20,
            borderRadius: AppRadius.tileAll,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nama, style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  AppStrings.saldoDanTransaksi(
                    formatRupiah(item.saldo),
                    item.jumlahTransaksi,
                  ),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          AppIconButton(variant: IconTileVariant.edit, onPressed: onEdit),
          const SizedBox(width: AppSpacing.s8),
          AppIconButton(variant: IconTileVariant.delete, onPressed: onDelete),
        ],
      ),
    );
  }

  (Color, Color) _warna(WalletCardVariant variant) {
    return switch (variant) {
      WalletCardVariant.blue => (AppColors.tintBlue, AppColors.accentBlue),
      WalletCardVariant.orange => (
        AppColors.tintOrange,
        AppColors.accentOrange,
      ),
      WalletCardVariant.pink => (AppColors.tintPink, AppColors.accentPink),
    };
  }
}
