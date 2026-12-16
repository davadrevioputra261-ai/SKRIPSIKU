import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/data_notifier.dart';
import '../../../../core/utils/dialogs.dart';
import '../../../../core/utils/file_storage.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection.dart';
import '../../domain/entities/research_image.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});
  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _picker = ImagePicker();
  List<ResearchImage>? _items;

  @override
  void initState() {
    super.initState();
    _load();
    dataVersion.addListener(_load);
  }

  @override
  void dispose() {
    dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final r = await researchImageRepo.getAll();
    if (mounted) setState(() => _items = r);
  }

  void _chooseSource() => showModalBottomSheet(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.gallery);
              },
            ),
          ]),
        ),
      );

  Future<void> _pick(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 2048);
    if (x == null || !mounted) return;
    await _openForm(newPath: x.path);
  }

  Future<void> _openForm({ResearchImage? existing, String? newPath}) async {
    final judul = TextEditingController(text: existing?.judulGambar ?? '');
    final caption = TextEditingController(text: existing?.caption ?? '');
    int? bab = existing?.terkaitBab;
    final previewPath = existing?.imagePath ?? newPath!;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(previewPath), height: 180, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              TextField(controller: judul, decoration: const InputDecoration(labelText: 'Judul gambar', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(
                controller: caption,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Caption', hintText: 'Contoh: Kondisi tanaman perlakuan P2 ulangan 1, 14 HST', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: bab,
                decoration: const InputDecoration(labelText: 'Terkait bab', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('Tidak terkait')),
                  for (var i = 1; i <= 5; i++) DropdownMenuItem<int?>(value: i, child: Text('Bab $i')),
                ],
                onChanged: (v) => setSheet(() => bab = v),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal'))),
                const SizedBox(width: 12),
                Expanded(child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Simpan'))),
              ]),
            ]),
          ),
        ),
      ),
    );

    if (saved != true) return;
    final title = judul.text.trim().isEmpty ? 'Foto ${fmtDate(DateTime.now())}' : judul.text.trim();

    if (existing == null) {
      final stored = await FileStorage.saveToAppDir(newPath!, 'research_images');
      await researchImageRepo.add(ResearchImage(
        judulGambar: title,
        caption: caption.text.trim(),
        imagePath: stored,
        terkaitBab: bab,
        tanggalFoto: DateTime.now(),
      ));
    } else {
      await researchImageRepo.update(ResearchImage(
        id: existing.id,
        judulGambar: title,
        caption: caption.text.trim(),
        imagePath: existing.imagePath,
        terkaitBab: bab,
        tanggalFoto: existing.tanggalFoto,
      ));
    }
  }

  Future<void> _showDetail(ResearchImage img) async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(img.judulGambar),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(img.imagePath))),
            const SizedBox(height: 12),
            if (img.caption.isNotEmpty) Text(img.caption),
            const SizedBox(height: 8),
            Text(
              '${fmtDateTime(img.tanggalFoto)}${img.terkaitBab == null ? '' : ' • Bab ${img.terkaitBab}'}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'delete'), child: const Text('Hapus')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'edit'), child: const Text('Edit')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'edit') {
      await _openForm(existing: img);
    } else if (action == 'delete' && await confirmDelete(context, img.judulGambar)) {
      await researchImageRepo.delete(img);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Galeri Foto Penelitian')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _chooseSource,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Tambah Foto'),
      ),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text('Belum ada foto dokumentasi.'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) {
                    final img = items[i];
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _showDetail(img),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(
                            child: SizedBox(
                              width: double.infinity,
                              child: Image.file(
                                File(img.imagePath),
                                fit: BoxFit.cover,
                                cacheWidth: 500,
                                errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 40)),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(img.judulGambar, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text(
                                img.caption.isEmpty ? fmtDate(img.tanggalFoto) : img.caption,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                              if (img.terkaitBab != null)
                                Text('Bab ${img.terkaitBab}', style: Theme.of(ctx).textTheme.labelSmall?.copyWith(color: Theme.of(ctx).colorScheme.primary)),
                            ]),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}
