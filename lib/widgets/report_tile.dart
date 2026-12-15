import 'package:flutter/material.dart';

import '../models/report.dart';
import 'ui_utils.dart';

class ReportTile extends StatelessWidget {
  final Report report;

  const ReportTile({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          statusIcon(report.status),
          color: statusColor(report.status),
        ),
        title: Text('${report.lineCode} · ${report.stopName}'),
        subtitle: Text(
          '${report.status.label} · Affluence ${crowdLabel(report.crowdLevel)}',
        ),
        trailing: Text(timeAgo(report.createdAt)),
      ),
    );
  }
}
