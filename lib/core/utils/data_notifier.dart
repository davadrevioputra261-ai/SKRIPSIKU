import 'package:flutter/foundation.dart';

/// Dinaikkan setiap ada perubahan data, supaya semua halaman otomatis refresh.
final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);
void notifyDataChanged() => dataVersion.value++;
