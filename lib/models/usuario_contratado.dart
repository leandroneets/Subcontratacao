class UsuarioContratado {
  final String id;
  final String nome;
  final String login;
  final bool ativo;
  final String? empresaContratanteId;
  final String? empresaContratanteNome;

  const UsuarioContratado({
    required this.id,
    required this.nome,
    required this.login,
    required this.ativo,
    required this.empresaContratanteId,
    required this.empresaContratanteNome,
  });

  factory UsuarioContratado.fromMap(Map<String, dynamic> map) {
    return UsuarioContratado(
      id: map['id'] as String,
      nome: (map['nome'] ?? '') as String,
      login: (map['login'] ?? '') as String,
      ativo: (map['ativo'] ?? true) as bool,
      empresaContratanteId: map['empresa_contratada_id'] as String?,
      empresaContratanteNome: map['empresa_contratada_nome'] as String?,
    );
  }
}
