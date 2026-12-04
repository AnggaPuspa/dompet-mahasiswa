import 'dart:ui';

import 'package:dompet_mahasiswa/pages/dashboard_page.dart';
import 'package:dompet_mahasiswa/pages/dompet_list_page.dart';
import 'package:dompet_mahasiswa/pages/kategori_list_page.dart';
import 'package:dompet_mahasiswa/pages/riwayat_page.dart';
import 'package:dompet_mahasiswa/pages/transaksi_form_page.dart';
import 'package:dompet_mahasiswa/theme/app_colors.dart';
import 'package:dompet_mahasiswa/theme/app_spacing.dart';
import 'package:dompet_mahasiswa/utils/app_assets.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Urutan tab shell. Sama dengan urutan anak [IndexedStack] dan ikon bilah.
const _tabDashboard = 0;
const _tabDompet = 1;
const _tabTransaksi = 2;
const _tabRiwayat = 3;
const _tabKategori = 4;

/// Kerangka aplikasi. Lima tujuan tetap di memori lewat [IndexedStack],
/// jadi pindah tab tidak membuang state halaman.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = _tabDashboard;

  int _dashboardRevision = 0;

  Future<void> _openTransaction() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TransaksiFormPage(
          onOpenWallets: () => _select(_tabDompet),
          onOpenCategories: () => _select(_tabKategori),
        ),
      ),
    );
    if (!mounted || saved != true) return;
    setState(() {
      _index = _tabDashboard;
      _dashboardRevision++;
    });
  }

  void _select(int index) {
    if (index == _tabTransaksi) {
      _openTransaction();
      return;
    }
    if (index == _index) {
      return;
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardPage(
            key: ValueKey(_dashboardRevision),
            isActive: _index == _tabDashboard,
            onLihatRiwayat: () => _select(_tabRiwayat),
            onOpenDompet: () => _select(_tabDompet),
          ),
          const DompetListPage(),
          const SizedBox.shrink(),
          RiwayatPage(
            isActive: _index == _tabRiwayat,
            onOpenWallets: () => _select(_tabDompet),
            onOpenCategories: () => _select(_tabKategori),
          ),
          const KategoriListPage(),
        ],
      ),
      bottomNavigationBar: RepaintBoundary(
        key: const Key('shell-navigation-bar'),
        child: ShellNavigationBar(selectedIndex: _index, onSelected: _select),
      ),
    );
  }
}

/// Bilah bawah frame Dashboard: empat ikon dan tombol tambah di tengah.
///
/// Urutan visual Figma: Dashboard, Dompet, tambah (Transaksi), Riwayat, Kategori.
/// Jalurnya bukan persegi. Berkas SVG sudah berisi lekukan di tengah, jadi
/// tombol tambah tidak menimpa bidang datar.
class ShellNavigationBar extends StatelessWidget {
  const ShellNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Tinggi jalur berwarna. Bagian tombol yang menonjol tidak masuk hitungan
  /// ini, supaya konten di belakangnya tetap kelihatan.
  static const double trackHeight = 56;

  /// Diameter lingkaran tombol tambah, tanpa blur.
  static const double fabExtent = 44;

  /// Area ketuk tombol tambah. Lebih besar dari lingkaran visual 44.
  static const double fabHitExtent = 56;

  /// Kanvas elips. Lebih besar dari [fabExtent] karena blur ikut tergambar.
  static const double fabAssetExtent = 80;

  /// Pusat lingkaran di dalam kanvas. Bukan tengah kanvas: blur di bawah
  /// lebih panjang, dan gesernya 2 px ke kanan.
  static const double fabCircleCenterX = 38;
  static const double fabCircleCenterY = 30;

  /// Jarak antar ikon kiri, dan antar ikon kanan, di frame 375. Bukan token.
  static const double iconGap = 43;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: trackHeight,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: SvgPicture.asset(
                        AppAssets.navBar,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s32,
                        ),
                        child: Row(
                          children: [
                            _NavButton(
                              semanticsId: 'nav_dashboard',
                              label: AppStrings.dashboard,
                              selected: selectedIndex == _tabDashboard,
                              asset: AppAssets.navHome,
                              onPressed: () => onSelected(_tabDashboard),
                            ),
                            const SizedBox(width: iconGap),
                            _NavButton(
                              semanticsId: 'nav_dompet',
                              label: AppStrings.dompet,
                              selected: selectedIndex == _tabDompet,
                              asset: AppAssets.navWallet,
                              onPressed: () => onSelected(_tabDompet),
                            ),
                            const Spacer(),
                            _NavButton(
                              semanticsId: 'nav_riwayat',
                              label: AppStrings.riwayat,
                              selected: selectedIndex == _tabRiwayat,
                              asset: AppAssets.navDocument,
                              onPressed: () => onSelected(_tabRiwayat),
                            ),
                            const SizedBox(width: iconGap),
                            _NavButton(
                              semanticsId: 'nav_kategori',
                              label: AppStrings.kategori,
                              selected: selectedIndex == _tabKategori,
                              asset: AppAssets.navCategory,
                              onPressed: () => onSelected(_tabKategori),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: -fabCircleCenterY,
                      left: constraints.maxWidth / 2 - fabCircleCenterX,
                      child: _AddButton(
                        onPressed: () => onSelected(_tabTransaksi),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Area gestur di bawah jalur. Warna sama dengan isi SVG supaya
          // tidak muncul pita putih di HP yang punya inset bawah.
          const ColoredBox(
            color: AppColors.primaryTint,
            child: SafeArea(
              top: false,
              child: SizedBox(width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slot layout tetap 24. Area ketuk melebar ke 48 tanpa menggeser ikon.
class _ExpandHit extends StatelessWidget {
  const _ExpandHit({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  static const double hitExtent = 48;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.s24,
      height: AppSpacing.s24,
      child: OverflowBox(
        minWidth: hitExtent,
        maxWidth: hitExtent,
        minHeight: hitExtent,
        maxHeight: hitExtent,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: hitExtent,
              height: hitExtent,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.semanticsId,
    required this.label,
    required this.selected,
    required this.asset,
    required this.onPressed,
  });

  /// Identifier semantik untuk alat uji di luar Flutter. Tidak tampil di layar.
  final String semanticsId;
  final String label;
  final bool selected;
  final String asset;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.primarySoft;
    return Semantics(
      identifier: semanticsId,
      button: true,
      child: Tooltip(
        message: label,
        child: _ExpandHit(
          onTap: onPressed,
          child: ShellNavIcon(asset: asset, color: color, selected: selected),
        ),
      ),
    );
  }
}

/// Ikon tab. [color] mengikuti tab yang sedang dipilih.
class ShellNavIcon extends StatelessWidget {
  const ShellNavIcon({
    super.key,
    required this.asset,
    required this.color,
    required this.selected,
  });

  final String asset;
  final Color color;
  final bool selected;

  /// Bayangan ikon tab yang sedang dipilih. Tombol tambah punya blur
  /// sendiri di berkas elips, jadi tidak dipakai di sini.
  static const double _shadowDy = 6;
  static const double _shadowSigma = 3;

  @override
  Widget build(BuildContext context) {
    final glyph = SvgPicture.asset(
      asset,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
    if (!selected) {
      return glyph;
    }
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Transform.translate(
          offset: const Offset(0, _shadowDy),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: _shadowSigma,
              sigmaY: _shadowSigma,
            ),
            child: SvgPicture.asset(
              asset,
              excludeFromSemantics: true,
              colorFilter: ColorFilter.mode(
                color.withValues(alpha: 0.35),
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        glyph,
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ShellNavigationBar.fabAssetExtent,
      height: ShellNavigationBar.fabAssetExtent,
      child: Stack(
        children: [
          SvgPicture.asset(AppAssets.navFab, excludeFromSemantics: true),
          Positioned(
            left:
                ShellNavigationBar.fabCircleCenterX -
                ShellNavigationBar.fabHitExtent / 2,
            top:
                ShellNavigationBar.fabCircleCenterY -
                ShellNavigationBar.fabHitExtent / 2,
            width: ShellNavigationBar.fabHitExtent,
            height: ShellNavigationBar.fabHitExtent,
            child: Semantics(
              identifier: 'nav_transaksi',
              button: true,
              child: Tooltip(
                message: AppStrings.transaksi,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPressed,
                  child: Center(
                    child: SvgPicture.asset(
                      AppAssets.navAdd,
                      excludeFromSemantics: true,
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
}
