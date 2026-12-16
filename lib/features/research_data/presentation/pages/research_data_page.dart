import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/data_notifier.dart';
import '../../../../core/utils/dialogs.dart';
import '../../../../core/utils/file_storage.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection.dart';
import '../../domain/entities/research_data.dart';

class ResearchDataPage extends StatefulWidget {
  const ResearchDataPage({super.key});
  @override
  State<ResearchDataPage> createState() => _ResearchDataPageState();
}

class _ResearchDataPageState extends State<ResearchDataPage> {
  List<ResearchData>? _items;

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
    final r = await researchDataRepo.getAll();
    if (mounted) setState(() => _items = r);
  }

  void _openForm([ResearchData? existing]) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => ResearchDataFormPage(existing: existing)));

  IconData _iconFor(String? path) {
    final ext = path == null ? '' : p.extension(path).toLowerCase();
    if (ext == '.pdf') return Icons.picture_as_pdf;
    if (path != null) return Icons.table_chart;
    return Icons.note_alt_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Data Riset')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Input Data'),
      ),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text('Belum ada data riset.\nTekan "Input Data" untuk menambah.', textAlign: TextAlign.center))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) {
                    final d = items[i];
                    return Dismissible(
                      key: ValueKey('data_${d.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) => confirmDelete(context, d.judulData),
                      onDismissed: (_) {
                        setState(() => items.removeAt(i));
                        researchDataRepo.delete(d);
                      },
                      child: Card(
                        child: ListTile(
                          leading: Icon(_iconFor(d.filePath), size: 32),
                          title: Text(d.judulData),
                          subtitle: Text(
                            '${d.kategori} • ${fmtDate(d.tanggalInput)}'
                            '${d.catatanParameter.isEmpty ? '' : '\n${d.catatanParameter}'}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: d.catatanParameter.isNotEmpty,
                          trailing: d.filePath == null
                              ? null
                              : IconButton(
                                  tooltip: 'Buka file',
                                  icon: const Icon(Icons.open_in_new),
                                  onPressed: () => OpenFilex.open(d.filePath!),
                                ),
                          onTap: () => _openForm(d),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class ResearchDataFormPage extends StatefulWidget {
  final ResearchData? existing;
  const ResearchDataFormPage({super.key, this.existing});
  @override
  State<ResearchDataFormPage> createState() => _ResearchDataFormPageState();
}

class _ResearchDataFormPageState extends State<ResearchDataFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _judul = TextEditingController(text: widget.existing?.judulData ?? '');
  late final _catatan = TextEditingController(text: widget.existing?.catatanParameter ?? '');
  late String _kategori = widget.existing?.kategori ?? AppConstants.kategoriData.first;
  late DateTime _tanggal = widget.existing?.tanggalInput ?? DateTime.now();
  late String? _filePath = widget.existing?.filePath;
  bool _newFilePicked = false;
  bool _saving = false;

  @override
  void dispose() {
    _judul.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final r = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'xls', 'csv', 'pdf'],
    );
    final path = r?.files.single.path;
    if (path != null) {
      setState(() {
        _filePath = path;
        _newFilePicked = true;
      });
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final old = widget.existing?.filePath;
    String? finalPath = _filePath;
    if (_newFilePicked && _filePath != null) {
      finalPath = await FileStorage.saveToAppDir(_filePath!, 'research_files');
    }
    if (old != null && old != finalPath) await FileStorage.deleteIfExists(old);

    final data = ResearchData(
      id: widget.existing?.id,
      judulData: _judul.text.trim(),
      kategori: _kategori,
      catatanParameter: _catatan.text.trim(),
      filePath: finalPath,
      tanggalInput: _tanggal,
    );
    if (widget.existing == null) {
      await researchDataRepo.add(data);
    } else {
      await researchDataRepo.update(data);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.existing == null ? 'Input Data Pengamatan' : 'Edit Data')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _judul,
                decoration: const InputDecoration(labelText: 'Judul data', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _kategori,
                decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
                items: [for (final k in AppConstants.kategoriData) DropdownMenuItem(value: k, child: Text(k))],
                onChanged: (v) => setState(() => _kategori = v ?? _kategori),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _catatan,
                minLines: 4,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Catatan / parameter pengamatan',
                  hintText: 'Contoh: Perlakuan P1, Ulangan 2, tinggi tanaman 12 cm, jumlah daun 6',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
                leading: const Icon(Icons.event),
                title: Text('Tanggal input: ${fmtDate(_tanggal)}'),
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.attach_file),
                label: const Text('Lampirkan file (Excel / CSV / PDF)'),
              ),
              if (_filePath != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.insert_drive_file),
                  title: Text(p.basename(_filePath!), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _filePath = null;
                      _newFilePicked = false;
                    }),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save),
                label: Text(_saving ? 'Menyimpan…' : 'Simpan'),
              ),
            ],
          ),
        ),
      );
}
