import 'package:flutter/material.dart';

import '../services/eta_calculator.dart';
import 'ui_utils.dart';

/// Un arrêt dans la liste ordonnée, avec son ETA.
class StopTile extends StatelessWidget {
  final StopEta item;
  final Color lineColor;

  const StopTile({super.key, required this.item, required this.lineColor});

  @override
  Widget build(BuildContext context) {
    final passed = item.state == StopState.passed;
    final current = item.state == StopState.current;
    final eta = item.eta;

    final String subtitle = switch (item.state) {
      StopState.passed => 'Déjà passé',
      StopState.current => 'Bus signalé ici',
      StopState.unknown => 'Aucune estimation',
      StopState.upcoming when eta == null => 'Bus immobilisé',
      StopState.upcoming when eta!.isBefore(DateTime.now()) =>
        'Probablement déjà passé',
      StopState.upcoming => 'Arrivée estimée',
    };

    return Card(
      color: current ? lineColor.withAlpha(40) : null,
      child: ListTile(
        leading: current
            ? Icon(Icons.directions_bus, color: lineColor)
            : Icon(
                Icons.radio_button_checked,
                color: passed ? Colors.grey : lineColor,
              ),
        title: Text(
          '${item.stop.stopOrder}. ${item.stop.name}',
          style: TextStyle(
            color: passed ? Colors.grey : null,
            fontWeight: current ? FontWeight.bold : null,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: eta == null
            ? null
            : Text(
                formatTime(eta),
                style: Theme.of(context).textTheme.titleMedium,
              ),
      ),
    );
  }
}
