class EmpresaContratante {
  final String id;
  final String nome;
  final String planta;
  final bool ativo;

  const EmpresaContratante({
    required this.id,
    required this.nome,
    required this.planta,
    required this.ativo,
  });

  factory EmpresaContratante.fromMap(Map<String, dynamic> map) {
    return EmpresaContratante(
      id: map['id'] as String,
      nome: (map['nome'] ?? '') as String,
      planta: (map['planta'] ?? '') as String,
      ativo: (map['ativo'] ?? true) as bool,
    );
  }
}
