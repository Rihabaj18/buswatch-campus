/// Les 4 états possibles d'un bus.
enum BusStatus {
  passage('PASSAGE', 'Passage'),
  complet('COMPLET', 'Complet'),
  retard('RETARD', 'Retard'),
  panne('PANNE', 'Panne');

  const BusStatus(this.code, this.label);

  final String code; // valeur enregistrée dans la base
  final String label; // texte affiché à l'écran

  static BusStatus fromCode(String code) =>
      BusStatus.values.firstWhere((s) => s.code == code);
}

/// Texte du niveau d'affluence (1 à 3).
String crowdLabel(int level) => switch (level) {
      1 => 'Faible',
      2 => 'Moyenne',
      _ => 'Élevée',
    };

/// Un signalement (table `reports`).
class Report {
  final int? id;
  final int lineId;
  final int stopId;
  final BusStatus status;
  final int crowdLevel;
  final DateTime createdAt;

  // Remplis par une jointure SQL, non enregistrés dans la table.
  final String? lineCode;
  final String? stopName;

  const Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
    this.lineCode,
    this.stopName,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'line_id': lineId,
        'stop_id': stopId,
        'status': status.code,
        'crowd_level': crowdLevel,
        'created_at': createdAt.toIso8601String(),
      };

  factory Report.fromMap(Map<String, Object?> map) => Report(
        id: map['id'] as int?,
        lineId: map['line_id'] as int,
        stopId: map['stop_id'] as int,
        status: BusStatus.fromCode(map['status'] as String),
        crowdLevel: map['crowd_level'] as int,
        createdAt: DateTime.parse(map['created_at'] as String),
        lineCode: map['line_code'] as String?,
        stopName: map['stop_name'] as String?,
      );
}
