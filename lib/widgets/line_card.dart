import 'package:flutter/material.dart';

import '../models/bus_line.dart';
import 'ui_utils.dart';

class LineCard extends StatelessWidget {
  final BusLine line;
  final int stopCount;
  final VoidCallback onTap;

  const LineCard({
    super.key,
    required this.line,
    required this.stopCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorFromHex(line.colorHex),
          foregroundColor: Colors.white,
          child: Text(line.code),
        ),
        title: Text(line.name),
        subtitle: Text('$stopCount arrêts'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
