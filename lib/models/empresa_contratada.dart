class EmpresaContratada {
  final String id;
  final String nome;
  final bool ativo;

  const EmpresaContratada({
    required this.id,
    required this.nome,
    required this.ativo,
  });

  factory EmpresaContratada.fromMap(Map<String, dynamic> map) {
    return EmpresaContratada(
      id: map['id'] as String,
      nome: (map['nome'] ?? '') as String,
      ativo: (map['ativo'] ?? true) as bool,
    );
  }
}
