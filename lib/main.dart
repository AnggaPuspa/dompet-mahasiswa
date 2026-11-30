import 'package:dompet_mahasiswa/infrastructure/persistence/isi_data_contoh.dart';
import 'package:dompet_mahasiswa/pages/main_shell.dart';
import 'package:dompet_mahasiswa/theme/app_theme.dart';
import 'package:dompet_mahasiswa/utils/app_strings.dart';
import 'package:flutter/material.dart';

void main() async {
  // Path dokumen Android belum siap sebelum binding ini.
  WidgetsFlutterBinding.ensureInitialized();
  // Sekali, dan hanya bila berkas masih kosong. Layar pertama jadi ada isinya.
  await isiDataContohJikaKosong();
  runApp(const DompetMahasiswaApp());
}

class DompetMahasiswaApp extends StatelessWidget {
  const DompetMahasiswaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Shell adalah layar awal. Form dibuka sebagai rute di atasnya.
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainShell(),
    );
  }
}
