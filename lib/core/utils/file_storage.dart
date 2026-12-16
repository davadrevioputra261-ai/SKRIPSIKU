import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Menyalin file hasil pick ke folder internal aplikasi agar tetap ada
/// walau file aslinya (cache/galeri) dipindah atau dihapus.
class FileStorage {
  static Future<String> saveToAppDir(String sourcePath, String subFolder) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, subFolder));
    if (!await dir.exists()) await dir.create(recursive: true);
    final name = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(sourcePath)}';
    final saved = await File(sourcePath).copy(p.join(dir.path, name));
    return saved.path;
  }

  static Future<void> deleteIfExists(String? path) async {
    if (path == null) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }
}
