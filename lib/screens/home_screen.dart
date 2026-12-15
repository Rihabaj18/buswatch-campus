import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../widgets/line_card.dart';
import '../widgets/report_tile.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = BusRepository();

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];
  List<Report> _reports = [];
  String _query = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lines = await _repository.getLines();
      final stops = await _repository.getAllStops();
      final reports = await _repository.getRecentReports();
      if (!mounted) return;
      setState(() {
        _lines = lines;
        _stops = stops;
        _reports = reports;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  // Ignore les majuscules et les accents : "cite" trouve "Cité".
  String _normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâ]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll('ô', 'o');

  /// Lignes dont le code, le nom ou un arrêt contient la recherche.
  List<BusLine> get _filteredLines {
    final q = _normalize(_query.trim());
    if (q.isEmpty) return _lines;
    return _lines.where((line) {
      if (_normalize('${line.code} ${line.name}').contains(q)) return true;
      return _stops.any(
        (s) => s.lineId == line.id && _normalize(s.name).contains(q),
      );
    }).toList();
  }

  // Ouvre un écran, puis recharge les données au retour.
  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final lines = _filteredLines;
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('BusWatch Campus')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const AddReportScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Signaler un bus'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Erreur : $_error'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                    children: [
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Rechercher une ligne ou un arrêt',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => setState(() => _query = value),
                      ),
                      const SizedBox(height: 16),
                      Text('Lignes', style: titleStyle),
                      if (lines.isEmpty)
                        const ListTile(title: Text('Aucun résultat')),
                      for (final line in lines)
                        LineCard(
                          line: line,
                          stopCount:
                              _stops.where((s) => s.lineId == line.id).length,
                          onTap: () => _open(LineDetailScreen(line: line)),
                        ),
                      const SizedBox(height: 16),
                      Text('Derniers signalements', style: titleStyle),
                      if (_reports.isEmpty)
                        const ListTile(title: Text('Aucun signalement')),
                      for (final report in _reports)
                        ReportTile(report: report),
                    ],
                  ),
                ),
    );
  }
}
