import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';

class AddReportScreen extends StatefulWidget {
  final int? initialLineId;

  const AddReportScreen({super.key, this.initialLineId});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repository = BusRepository();

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];
  int? _lineId;
  int? _stopId;
  BusStatus _status = BusStatus.passage;
  int _crowd = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadLines();
  }

  Future<void> _loadLines() async {
    final lines = await _repository.getLines();
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _lineId = widget.initialLineId;
    });
    if (widget.initialLineId != null) {
      await _selectLine(widget.initialLineId!);
    }
  }

  // Quand la ligne change, on recharge ses arrêts.
  Future<void> _selectLine(int lineId) async {
    setState(() {
      _lineId = lineId;
      _stopId = null;
      _stops = [];
    });
    final stops = await _repository.getStops(lineId);
    if (!mounted || _lineId != lineId) return;
    setState(() => _stops = stops);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final wait = await _repository.addReport(
        Report(
          lineId: _lineId!,
          stopId: _stopId!,
          status: _status,
          crowdLevel: _crowd,
          createdAt: DateTime.now(),
        ),
      );
      if (!mounted) return;
      if (wait != null) {
        setState(() => _saving = false);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Anti-spam : réessayez dans ${wait.inSeconds + 1} secondes '
              'pour cette ligne.',
            ),
          ),
        );
        return;
      }
      messenger.showSnackBar(
        const SnackBar(content: Text('Merci ! Signalement enregistré.')),
      );
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Erreur : $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un bus')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. La ligne
            DropdownButtonFormField<int>(
              key: ValueKey('lines-${_lines.length}'),
              initialValue: _lines.isEmpty ? null : _lineId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Ligne',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final line in _lines)
                  DropdownMenuItem(
                    value: line.id,
                    child: Text(
                      '${line.code} · ${line.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (id) {
                if (id != null) _selectLine(id);
              },
              validator: (id) => id == null ? 'Choisissez une ligne' : null,
            ),
            const SizedBox(height: 16),
            // 2. L'arrêt (la clé vide le champ quand la ligne change)
            DropdownButtonFormField<int>(
              key: ValueKey('stops-$_lineId-${_stops.length}'),
              initialValue: _stopId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Arrêt',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final stop in _stops)
                  DropdownMenuItem(value: stop.id, child: Text(stop.name)),
              ],
              onChanged: (id) => setState(() => _stopId = id),
              validator: (id) => id == null ? 'Choisissez un arrêt' : null,
            ),
            const SizedBox(height: 16),
            // 3. L'état
            Text('État du bus', style: titleStyle),
            Wrap(
              spacing: 8,
              children: [
                for (final status in BusStatus.values)
                  ChoiceChip(
                    label: Text(status.label),
                    selected: _status == status,
                    onSelected: (_) => setState(() => _status = status),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // 4. L'affluence
            Text('Affluence', style: titleStyle),
            Wrap(
              spacing: 8,
              children: [
                for (var level = 1; level <= 3; level++)
                  ChoiceChip(
                    label: Text('$level : ${crowdLabel(level)}'),
                    selected: _crowd == level,
                    onSelected: (_) => setState(() => _crowd = level),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: const Icon(Icons.send),
              label: const Text('Envoyer le signalement'),
            ),
          ],
        ),
      ),
    );
  }
}
