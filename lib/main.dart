import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/database/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await DatabaseHelper.instance.database; // buat DB + seed Bab 1-5 saat pertama kali
  runApp(const SkripsiApp());
}
