import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/report.dart';

Color colorFromHex(String hex) => Color(int.parse('FF$hex', radix: 16));

String formatTime(DateTime time) => DateFormat('HH:mm').format(time);

/// "à l'instant", "il y a 5 min", "il y a 2 h"...
String timeAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return "à l'instant";
  if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'il y a ${diff.inHours} h';
  return 'il y a ${diff.inDays} j';
}

Color statusColor(BusStatus status) => switch (status) {
      BusStatus.passage => Colors.green.shade700,
      BusStatus.complet => Colors.deepOrange.shade700,
      BusStatus.retard => Colors.amber.shade800,
      BusStatus.panne => Colors.red.shade700,
    };

IconData statusIcon(BusStatus status) => switch (status) {
      BusStatus.passage => Icons.directions_bus,
      BusStatus.complet => Icons.groups,
      BusStatus.retard => Icons.schedule,
      BusStatus.panne => Icons.build,
    };
