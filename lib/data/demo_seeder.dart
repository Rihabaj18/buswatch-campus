import 'package:sqflite/sqflite.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';

/// Jeu de données initial : 4 lignes, 5 à 7 arrêts chacune, 3 signalements.
class DemoSeeder {
  // Chaque arrêt : (nom, minutes depuis l'arrêt précédent)
  static const _data = [
    (
      code: 'L1',
      name: 'Gare - Centre-Ville - EST Nador',
      color: '1E6FB8',
      stops: [
        ('Gare Routière', 0),
        ('Centre-Ville', 5),
        ('Bibliothèque', 6),
        ('Cité Universitaire', 8),
        ('Faculté', 4),
        ('EST Nador', 5),
      ],
    ),
    (
      code: 'L2',
      name: 'Al Matar - Faculté Pluridisciplinaire',
      color: '2E9E8F',
      stops: [
        ('Al Matar', 0),
        ('Hay Al Matar', 4),
        ('Marché Central', 6),
        ('Hôpital Hassani', 5),
        ('Faculté Pluridisciplinaire', 7),
      ],
    ),
    (
      code: 'L3',
      name: 'Beni Ensar - EST Nador',
      color: 'D9661F',
      stops: [
        ('Beni Ensar', 0),
        ('Port', 4),
        ('Corniche', 7),
        ('Centre-Ville', 5),
        ('Préfecture', 3),
        ('EST Nador', 9),
      ],
    ),
    (
      code: 'L12',
      name: 'Selouane - Campus Universitaire',
      color: '6A4C93',
      stops: [
        ('Selouane Centre', 0),
        ('Zone Industrielle', 6),
        ('Al Aaroui Route', 5),
        ('Gare Routière', 8),
        ('Centre-Ville', 5),
        ('Cité Universitaire', 7),
        ('Campus Universitaire', 4),
      ],
    ),
  ];

  static Future<void> seed(Database db) async {
    final stopIds = <String, List<int>>{};
    final lineIds = <String, int>{};

    for (final line in _data) {
      final lineId = await db.insert(
        'bus_lines',
        BusLine(code: line.code, name: line.name, colorHex: line.color).toMap(),
      );
      lineIds[line.code] = lineId;
      stopIds[line.code] = [];
      for (var i = 0; i < line.stops.length; i++) {
        final (name, mins) = line.stops[i];
        final stopId = await db.insert(
          'bus_stops',
          BusStop(
            lineId: lineId,
            name: name,
            stopOrder: i + 1,
            minsFromPrev: mins,
          ).toMap(),
        );
        stopIds[line.code]!.add(stopId);
      }
    }

    // (ligne, index de l'arrêt, état, affluence, il y a X minutes)
    const demoReports = [
      ('L1', 1, BusStatus.passage, 2, 4),
      ('L2', 2, BusStatus.retard, 1, 12),
      ('L12', 3, BusStatus.complet, 3, 20),
    ];
    final now = DateTime.now();
    for (final (code, stopIndex, status, crowd, minutesAgo) in demoReports) {
      await db.insert(
        'reports',
        Report(
          lineId: lineIds[code]!,
          stopId: stopIds[code]![stopIndex],
          status: status,
          crowdLevel: crowd,
          createdAt: now.subtract(Duration(minutes: minutesAgo)),
        ).toMap(),
      );
    }
  }
}
