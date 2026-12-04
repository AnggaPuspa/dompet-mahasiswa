import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/domain/entities/kategori.dart';
import 'package:dompet_mahasiswa/domain/value_objects/jenis_kategori.dart';
import 'package:dompet_mahasiswa/pages/kategori_form_page.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/theme/app_text_styles.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:dompet_mahasiswa/utils/snackbar_helper.dart';
import 'package:dompet_mahasiswa/widgets/app_badge.dart';
import 'package:dompet_mahasiswa/widgets/app_filter_chip.dart';
import 'package:dompet_mahasiswa/widgets/category_card.dart';
import 'package:dompet_mahasiswa/widgets/empty_state.dart';
import 'package:flutter/material.dart';

class KategoriListPage extends StatefulWidget {
  const KategoriListPage({super.key});

  @override
  State<KategoriListPage> createState() => _KategoriListPageState();
}

class _KategoriListPageState extends State<KategoriListPage> {
  final _database = DatabaseHelper.instance;
  List<Kategori> _categories = [];
  JenisKategori? _filter;
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final categories = await _database.getAllKategori();
      if (!mounted) return;
      setState(() => _categories = categories);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
      showErrorSnackbar(context, AppStrings.gagalMemuatKategori);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Kategori? category]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => KategoriFormPage(id: category?.id)),
    );
    if (mounted && saved == true) {
      _filter = null;
      await _load();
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
                  _header(),
                  const SizedBox(height: AppSpacing.s24),
                  Expanded(child: _buildContent()),
                ],
              ),
            ),
          ),
        ],
      ),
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
              AppStrings.kategori,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.heading19,
            ),
          ),
          SizedBox(
            width: AppSpacing.s24,
            height: AppSpacing.s24,
            child: OverflowBox(
              minWidth: 48,
              maxWidth: 48,
              minHeight: 48,
              maxHeight: 48,
              child: IconButton(
                tooltip: AppStrings.tambahKategori,
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add, color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.gagalMemuatKategori,
        actionLabel: AppStrings.cobaLagi,
        onAction: _load,
      );
    }
    if (_categories.isEmpty) {
      return EmptyState(
        padding: EdgeInsets.zero,
        title: AppStrings.belumAdaKategori,
        message: AppStrings.pesanKategoriKosong,
        actionLabel: AppStrings.tambahKategori,
        onAction: _openForm,
      );
    }

    final filter = _filter;
    final visible = filter == null
        ? _categories
        : _categories
              .where((category) => category.jenis == filter.value)
              .toList();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppFilterChipBar<JenisKategori?>(
          selected: filter,
          onSelected: (value) => setState(() => _filter = value),
          options: const [
            AppFilterOption(value: null, label: AppStrings.semua),
            AppFilterOption(
              value: JenisKategori.pemasukan,
              label: AppStrings.pemasukan,
            ),
            AppFilterOption(
              value: JenisKategori.pengeluaran,
              label: AppStrings.pengeluaran,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s24),
        Row(
          children: [
            Text(_label(filter), style: AppTextStyles.heading19),
            const SizedBox(width: AppSpacing.s6),
            AppCountBadge(count: visible.length),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        if (visible.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.s16),
            child: Text(
              AppStrings.kategoriFilterKosong,
              style: AppTextStyles.body,
            ),
          ),
        for (final category in visible)
          CategoryCard(
            key: ValueKey(category.id),
            name: category.nama,
            jenis: category.jenis,
            style: CategoryCardStyle.forCategory(category.nama, category.jenis),
            margin: const EdgeInsets.only(bottom: AppSpacing.s16),
            onTap: () => _openForm(category),
          ),
      ],
    );
  }

  String _label(JenisKategori? type) => switch (type) {
    null => AppStrings.semuaKategori,
    JenisKategori.pemasukan => AppStrings.pemasukan,
    JenisKategori.pengeluaran => AppStrings.pengeluaran,
  };
}
