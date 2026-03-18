class TipoContrato {
  final String id;
  final String nome;
  final String materialVai;
  final String materialVolta;

  const TipoContrato({
    required this.id,
    required this.nome,
    required this.materialVai,
    required this.materialVolta,
  });

  factory TipoContrato.fromMap(Map<String, dynamic> map) {
    return TipoContrato(
      id: (map['id'] ?? '').toString(),
      nome: (map['nome'] ?? map['Nome'] ?? '').toString(),
      materialVai: (map['materialvai'] ?? map['MaterialVai'] ?? '').toString(),
      materialVolta:
          (map['materialvolta'] ?? map['MaterialVolta'] ?? '').toString(),
    );
  }
}
