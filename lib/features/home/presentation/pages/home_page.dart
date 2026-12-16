import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/status_color.dart';
import '../../../../core/utils/data_notifier.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../injection.dart';
import '../../domain/usecases/get_dashboard_stats.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DashboardStats? _stats;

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
    final s = await getDashboardStats();
    if (mounted) setState(() => _stats = s);
  }

  @override
  Widget build(BuildContext context) {
    final s = _stats;
    return Scaffold(
      appBar: AppBar(title: const Text('Progres Skripsi')),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ProgressCard(s),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _MiniStat(Icons.science, 'Data Riset', s.totalData)),
                    const SizedBox(width: 12),
                    Expanded(child: _MiniStat(Icons.photo_library, 'Foto', s.totalFoto)),
                  ]),
                  const SizedBox(height: 12),
                  _PerBabCard(s),
                  const SizedBox(height: 12),
                  _RevisiCard(s),
                ],
              ),
            ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final DashboardStats s;
  const _ProgressCard(this.s);

  @override
  Widget build(BuildContext context) {
    final pct = (s.progress * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Progres Keseluruhan', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('$pct%', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: s.progress, minHeight: 10, borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 8),
          Text('${s.selesai} dari ${s.totalSubBab} sub-bab selesai • ${s.totalKata} kata'),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 4, children: [
            _chip(AppConstants.statusSelesai, s.selesai),
            _chip(AppConstants.statusRevisi, s.revisi),
            _chip(AppConstants.statusDraft, s.draft),
            _chip(AppConstants.statusBelum, s.belumMulai),
          ]),
        ]),
      ),
    );
  }

  Widget _chip(String status, int n) => Chip(
        avatar: CircleAvatar(backgroundColor: statusColor(status), radius: 6),
        label: Text('$status: $n'),
        visualDensity: VisualDensity.compact,
      );
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  const _MiniStat(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$value', style: Theme.of(context).textTheme.headlineSmall),
              Text(label),
            ]),
          ]),
        ),
      );
}

class _PerBabCard extends StatelessWidget {
  final DashboardStats s;
  const _PerBabCard(this.s);

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Progres per Bab', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final b in s.perBab)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Bab ${b.nomor} — ${b.judul}  (${b.selesai}/${b.total})'),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: b.ratio, borderRadius: BorderRadius.circular(8)),
                ]),
              ),
          ]),
        ),
      );
}

class _RevisiCard extends StatelessWidget {
  final DashboardStats s;
  const _RevisiCard(this.s);

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Catatan Revisi Terakhir', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (s.revisiTerakhir.isEmpty)
              const Text('Belum ada sub-bab berstatus Revisi. 🎉')
            else
              for (final c in s.revisiTerakhir)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.edit_note, color: Colors.orange),
                  title: Text(c.judulSubBab),
                  subtitle: Text(
                    '${c.isiTeks.trim().isEmpty ? '(belum ada isi)' : c.isiTeks.trim()}\n${fmtDateTime(c.updatedAt)}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  isThreeLine: true,
                ),
          ]),
        ),
      );
}
