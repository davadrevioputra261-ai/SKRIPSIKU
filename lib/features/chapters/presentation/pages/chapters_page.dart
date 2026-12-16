import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/status_color.dart';
import '../../../../core/utils/data_notifier.dart';
import '../../../../core/utils/dialogs.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection.dart';
import '../../domain/entities/chapter.dart';

class ChaptersPage extends StatefulWidget {
  const ChaptersPage({super.key});
  @override
  State<ChaptersPage> createState() => _ChaptersPageState();
}

class _ChaptersPageState extends State<ChaptersPage> {
  List<Chapter>? _items;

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
    final r = await chapterRepo.getAll();
    if (mounted) setState(() => _items = r);
  }

  Future<void> _addSub(int bab, String judulBab) async {
    final ctrl = TextEditingController();
    final judul = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tambah sub-bab (Bab $bab)'),
        content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(labelText: 'Judul sub-bab')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Tambah')),
        ],
      ),
    );
    if (judul == null || judul.isEmpty) return;
    await chapterRepo.add(Chapter(
      nomorBab: bab,
      judulBab: judulBab,
      judulSubBab: judul,
      updatedAt: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final grouped = <int, List<Chapter>>{};
    for (final c in items ?? <Chapter>[]) {
      grouped.putIfAbsent(c.nomorBab, () => []).add(c);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sub-Bab Skripsi')),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final e in grouped.entries)
                  Card(
                    child: ExpansionTile(
                      key: PageStorageKey('bab_${e.key}'),
                      title: Text('BAB ${e.key} — ${e.value.first.judulBab}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${e.value.where((c) => c.statusRevisi == AppConstants.statusSelesai).length}/${e.value.length} sub-bab selesai'),
                      children: [
                        for (final c in e.value)
                          ListTile(
                            title: Text(c.judulSubBab),
                            subtitle: Text('${c.jumlahKata} kata • ${fmtDate(c.updatedAt)}'),
                            trailing: Chip(
                              label: Text(c.statusRevisi, style: const TextStyle(fontSize: 12)),
                              backgroundColor: statusColor(c.statusRevisi).withValues(alpha: 0.15),
                              side: BorderSide.none,
                              visualDensity: VisualDensity.compact,
                            ),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterEditPage(chapter: c))),
                          ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => _addSub(e.key, e.value.first.judulBab),
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah sub-bab'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class ChapterEditPage extends StatefulWidget {
  final Chapter chapter;
  const ChapterEditPage({super.key, required this.chapter});
  @override
  State<ChapterEditPage> createState() => _ChapterEditPageState();
}

class _ChapterEditPageState extends State<ChapterEditPage> {
  late final _judul = TextEditingController(text: widget.chapter.judulSubBab);
  late final _isi = TextEditingController(text: widget.chapter.isiTeks);
  late String _status = widget.chapter.statusRevisi;

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    var status = _status;
    // Otomatis jadi Draft jika mulai diisi.
    if (status == AppConstants.statusBelum && _isi.text.trim().isNotEmpty) {
      status = AppConstants.statusDraft;
    }
    await chapterRepo.update(widget.chapter.copyWith(
      judulSubBab: _judul.text.trim().isEmpty ? widget.chapter.judulSubBab : _judul.text.trim(),
      isiTeks: _isi.text,
      statusRevisi: status,
      updatedAt: DateTime.now(),
    ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (await confirmDelete(context, widget.chapter.judulSubBab)) {
      await chapterRepo.delete(widget.chapter.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text('Bab ${widget.chapter.nomorBab}'),
          actions: [
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
            IconButton(icon: const Icon(Icons.check), onPressed: _save),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(controller: _judul, decoration: const InputDecoration(labelText: 'Judul sub-bab', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
              items: [for (final s in AppConstants.statusList) DropdownMenuItem(value: s, child: Text(s))],
              onChanged: (v) => setState(() => _status = v ?? _status),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _isi,
              minLines: 14,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(labelText: 'Isi teks', alignLabelWithHint: true, border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Simpan')),
          ],
        ),
      );
}
