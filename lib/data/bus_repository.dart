import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/anti_spam.dart';
import 'db_helper.dart';

/// Toutes les requêtes SQL sont ici : les écrans n'écrivent jamais de SQL.
class BusRepository {
  Future<List<BusLine>> getLines() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('bus_lines', orderBy: 'id');
    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusStop>> getAllStops() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('bus_stops', orderBy: 'line_id, stop_order');
    return rows.map(BusStop.fromMap).toList();
  }

  Future<List<BusStop>> getStops(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  /// Les derniers signalements, toutes lignes confondues.
  Future<List<Report>> getRecentReports({int limit = 5}) async {
    final db = await DbHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT r.*, l.code AS line_code, s.name AS stop_name
      FROM reports r
      JOIN bus_lines l ON l.id = r.line_id
      JOIN bus_stops s ON s.id = r.stop_id
      ORDER BY r.created_at DESC, r.id DESC
      LIMIT ?
    ''', [limit]);
    return rows.map(Report.fromMap).toList();
  }

  /// Le dernier signalement d'une ligne (ou null).
  Future<Report?> getLastReport(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  /// Enregistre un signalement, sauf si l'anti-spam le bloque.
  /// Retourne null si c'est réussi, sinon le temps restant à attendre.
  Future<Duration?> addReport(Report report) async {
    final last = await getLastReport(report.lineId);
    final wait = AntiSpam.remaining(last?.createdAt, report.createdAt);
    if (wait != null) return wait;

    final db = await DbHelper.instance.database;
    await db.insert('reports', report.toMap());
    return null;
  }
}
