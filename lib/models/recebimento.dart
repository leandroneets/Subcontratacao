class Recebimento {
  final String id;
  final DateTime createdAt;
  final String fichaColheita;
  final DateTime? horaSaidaCampo;
  final DateTime? horaChegadaPlanta;

  const Recebimento({
    required this.id,
    required this.createdAt,
    required this.fichaColheita,
    this.horaSaidaCampo,
    this.horaChegadaPlanta,
  });

  factory Recebimento.fromMap(Map<String, dynamic> map) {
    return Recebimento(
      id: (map['id'] ?? '').toString(),
      createdAt: DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now(),
      fichaColheita: (map['FichaColheita'] ?? map['fichacolheita'] ?? '').toString(),
      horaSaidaCampo: _toDateTime(map['HoraSaidaCampo'] ?? map['horasaidacampo']),
      horaChegadaPlanta: _toDateTime(map['HoraChegadaPlanta'] ?? map['horachegadaplanta']),
    );
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
