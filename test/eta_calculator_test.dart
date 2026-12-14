import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/anti_spam.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Exemple du cahier des charges (section 2.2).
  const mins = [0, 5, 6, 8, 4];
  final stops = [
    for (var i = 0; i < mins.length; i++)
      BusStop(
        id: i + 1,
        lineId: 1,
        name: 'Arrêt ${i + 1}',
        stopOrder: i + 1,
        minsFromPrev: mins[i],
      ),
  ];
  final seenAt = DateTime(2026, 12, 16, 8, 10);

  Report report(BusStatus status) => Report(
    lineId: 1,
    stopId: 2,
    status: status,
    crowdLevel: 2,
    createdAt: seenAt,
  );

  test('ETA : 08:16, 08:24, 08:28', () {
    final result =
    EtaCalculator.compute(stops, report(BusStatus.passage), seenAt);
    expect(result[0].state, StopState.passed);
    expect(result[1].state, StopState.current);
    expect(result[2].eta, DateTime(2026, 12, 16, 8, 16));
    expect(result[3].eta, DateTime(2026, 12, 16, 8, 24));
    expect(result[4].eta, DateTime(2026, 12, 16, 8, 28));
  });

  test('Bus en panne : pas d\'ETA', () {
    final result = EtaCalculator.compute(stops, report(BusStatus.panne), seenAt);
    expect(result[2].eta, isNull);
  });

  test('Signalement de plus d\'une heure : ignoré', () {
    final later = seenAt.add(const Duration(minutes: 61));
    final result =
    EtaCalculator.compute(stops, report(BusStatus.passage), later);
    expect(result[2].state, StopState.unknown);
  });

  test('Anti-spam : bloqué pendant 2 minutes', () {
    final after1 = seenAt.add(const Duration(minutes: 1));
    final after2 = seenAt.add(const Duration(minutes: 2));
    expect(AntiSpam.remaining(seenAt, after1), const Duration(minutes: 1));
    expect(AntiSpam.remaining(seenAt, after2), isNull);
    expect(AntiSpam.remaining(null, seenAt), isNull);
  });
}
