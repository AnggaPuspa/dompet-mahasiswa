import 'package:dompet_mahasiswa/infrastructure/persistence/isi_data_contoh.dart';
import 'package:dompet_mahasiswa/pages/splash_page.dart';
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
    // Splash dulu. Shell baru dibuka setelah tombol mulai ditekan.
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SplashPage(),
    );
  }
}
