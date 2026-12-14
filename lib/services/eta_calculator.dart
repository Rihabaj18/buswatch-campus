import '../models/bus_stop.dart';
import '../models/report.dart';

/// Situation d'un arrêt par rapport au dernier bus signalé.
enum StopState { passed, current, upcoming, unknown }

class StopEta {
  final BusStop stop;
  final StopState state;
  final DateTime? eta; // null si l'arrêt n'est pas à venir

  const StopEta(this.stop, this.state, [this.eta]);
}

class EtaCalculator {
  /// Au-delà d'une heure, un signalement n'est plus considéré comme récent.
  static const validity = Duration(minutes: 60);

  static bool isRecent(Report report, DateTime now) =>
      now.difference(report.createdAt) <= validity;

  /// [stops] doit être trié par stopOrder.
  static List<StopEta> compute(
      List<BusStop> stops,
      Report? report,
      DateTime now,
      ) {
    final index = report == null || !isRecent(report, now)
        ? -1
        : stops.indexWhere((s) => s.id == report.stopId);

    if (index == -1) {
      return [for (final s in stops) StopEta(s, StopState.unknown)];
    }

    final result = <StopEta>[];
    var time = report!.createdAt;
    for (var i = 0; i < stops.length; i++) {
      if (i < index) {
        result.add(StopEta(stops[i], StopState.passed));
      } else if (i == index) {
        result.add(StopEta(stops[i], StopState.current));
      } else {
        // On additionne les durées inter-arrêts.
        time = time.add(Duration(minutes: stops[i].minsFromPrev));
        // Un bus en panne est immobilisé : pas d'ETA.
        final eta = report.status == BusStatus.panne ? null : time;
        result.add(StopEta(stops[i], StopState.upcoming, eta));
      }
    }
    return result;
  }
}
