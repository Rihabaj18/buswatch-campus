import 'dart:async';

import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../widgets/stop_tile.dart';
import '../widgets/ui_utils.dart';
import 'add_report_screen.dart';

class LineDetailScreen extends StatefulWidget {
  final BusLine line;

  const LineDetailScreen({super.key, required this.line});

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  final _repository = BusRepository();

  List<BusStop> _stops = [];
  Report? _report;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Rafraîchit l'affichage toutes les 30 secondes.
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final stops = await _repository.getStops(widget.line.id!);
    final report = await _repository.getLastReport(widget.line.id!);
    if (!mounted) return;
    setState(() {
      _stops = stops;
      _report = report;
      _loading = false;
    });
  }

  Future<void> _addReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddReportScreen(initialLineId: widget.line.id),
      ),
    );
    if (mounted) await _load();
  }

  Widget _banner(DateTime now) {
    final report = _report;
    if (report == null || !EtaCalculator.isRecent(report, now)) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Aucun signalement récent'),
          subtitle: Text('Soyez le premier à signaler ce bus.'),
        ),
      );
    }
    final stop = _stops.firstWhere((s) => s.id == report.stopId);
    return Card(
      child: ListTile(
        leading: Icon(
          statusIcon(report.status),
          color: statusColor(report.status),
        ),
        title: Text('${report.status.label} à ${stop.name}'),
        subtitle: Text(
          'Vu à ${formatTime(report.createdAt)} (${timeAgo(report.createdAt)})'
          ' · Affluence ${crowdLabel(report.crowdLevel)}'
          ' (${report.crowdLevel}/3)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final color = colorFromHex(widget.line.colorHex);
    final items = EtaCalculator.compute(_stops, _report, now);

    return Scaffold(
      appBar: AppBar(
        title: Text('Ligne ${widget.line.code}'),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addReport,
        icon: const Icon(Icons.add),
        label: const Text('Signaler'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
              children: [
                Text(
                  widget.line.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                _banner(now),
                const SizedBox(height: 8),
                for (final item in items)
                  StopTile(item: item, lineColor: color),
              ],
            ),
    );
  }
}
