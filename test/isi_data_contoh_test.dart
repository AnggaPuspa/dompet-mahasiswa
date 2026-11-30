import 'dart:io';

import 'package:dompet_mahasiswa/database/database_helper.dart';
import 'package:dompet_mahasiswa/infrastructure/persistence/isi_data_contoh.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('dompet_contoh_');
    DatabaseHelper.pathResolver = () async =>
        join(tempDir.path, 'dompet_mahasiswa.db');
    await DatabaseHelper.reset();
  });

  tearDown(() async {
    await DatabaseHelper.reset();
    DatabaseHelper.pathResolver = DatabaseHelper.lokasiBawaan;
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'database kosong diisi sekali, pemanggilan kedua tidak menggandakan',
    () async {
      await isiDataContohJikaKosong();
      final dompet = await DatabaseHelper.instance.getAllDompet();
      final transaksi = await DatabaseHelper.instance.getAllTransaksi();
      expect(dompet, hasLength(2));
      expect(transaksi, hasLength(7));

      await isiDataContohJikaKosong();
      expect(await DatabaseHelper.instance.getAllDompet(), hasLength(2));
      expect(await DatabaseHelper.instance.getAllTransaksi(), hasLength(7));
    },
  );
}
