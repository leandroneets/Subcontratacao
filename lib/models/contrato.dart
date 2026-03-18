class Contrato {
  final String id;
  final String empresaContratanteId;
  final String empresaContratadaId;
  final String usuarioContratanteRegistroId;
  final String tipoContratoId;
  final bool ativo;
  final String infoRecord;
  final double precoContrato;
  final DateTime? createdAt;

  final String? empresaContratanteNome;
  final String? empresaContratadaNome;
  final String? tipoContratoNome;
  final String? usuarioContratanteRegistroNome;

  const Contrato({
    required this.id,
    required this.empresaContratanteId,
    required this.empresaContratadaId,
    required this.usuarioContratanteRegistroId,
    required this.tipoContratoId,
    required this.ativo,
    required this.infoRecord,
    required this.precoContrato,
    required this.createdAt,
    this.empresaContratanteNome,
    this.empresaContratadaNome,
    this.tipoContratoNome,
    this.usuarioContratanteRegistroNome,
  });

  Contrato copyWith({
    String? empresaContratanteNome,
    String? empresaContratadaNome,
    String? tipoContratoNome,
    String? usuarioContratanteRegistroNome,
    bool? ativo,
  }) {
    return Contrato(
      id: id,
      empresaContratanteId: empresaContratanteId,
      empresaContratadaId: empresaContratadaId,
      usuarioContratanteRegistroId: usuarioContratanteRegistroId,
      tipoContratoId: tipoContratoId,
      ativo: ativo ?? this.ativo,
      infoRecord: infoRecord,
      precoContrato: precoContrato,
      createdAt: createdAt,
      empresaContratanteNome:
          empresaContratanteNome ?? this.empresaContratanteNome,
      empresaContratadaNome:
          empresaContratadaNome ?? this.empresaContratadaNome,
      tipoContratoNome: tipoContratoNome ?? this.tipoContratoNome,
      usuarioContratanteRegistroNome:
          usuarioContratanteRegistroNome ?? this.usuarioContratanteRegistroNome,
    );
  }

  factory Contrato.fromMap(Map<String, dynamic> map) {
    final infoRecordValue =
        _readFirstExisting(map, ['InfoRecord', 'inforecord', 'info_record']);
    final precoContratoValue = _readFirstExisting(
      map,
      ['PrecoContrato', 'precocontrato', 'preco_contrato'],
    );

    return Contrato(
      id: (map['id'] ?? '').toString(),
      empresaContratanteId: (map['empresa_contratante_id'] ?? '').toString(),
      empresaContratadaId: (map['empresa_contratada_id'] ?? '').toString(),
      usuarioContratanteRegistroId:
          (map['usuario_contratante_registro_id'] ?? '').toString(),
      tipoContratoId: (map['tipo_contrato_id'] ?? '').toString(),
      ativo: _toBool(_readFirstExisting(map, ['Ativo', 'ativo'])),
      infoRecord: (infoRecordValue ?? '').toString(),
      precoContrato: _toDouble(precoContratoValue),
      createdAt: _toDateTime(map['created_at']),
    );
  }

  static dynamic _readFirstExisting(
    Map<String, dynamic> map,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (map.containsKey(key)) return map[key];
    }
    return null;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    }
    return 0;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 't';
    }
    return false;
  }
}
