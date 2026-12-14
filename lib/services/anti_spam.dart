/// Bloque un nouveau signalement sur la même ligne pendant 2 minutes.
class AntiSpam {
  static const delay = Duration(minutes: 2);

  /// Retourne le temps restant à attendre, ou null si on peut signaler.
  static Duration? remaining(DateTime? lastReport, DateTime now) {
    if (lastReport == null) return null;
    final elapsed = now.difference(lastReport);
    if (elapsed.isNegative || elapsed >= delay) return null;
    return delay - elapsed;
  }
}
