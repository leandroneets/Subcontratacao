enum ProfileKind { contratante, contratado }

enum AppPage { home, empresas, usuarios, minhaEmpresa, contrato, recebimento }

class AppProfile {
  final String id;
  final String nome;
  final String login;
  final bool ativo;
  final ProfileKind kind;
  final String? empresaContratanteId;
  final String? empresaContratanteNome;

  const AppProfile({
    required this.id,
    required this.nome,
    required this.login,
    required this.ativo,
    required this.kind,
    this.empresaContratanteId,
    this.empresaContratanteNome,
  });

  bool get isContratanteUser => kind == ProfileKind.contratante;
  bool get canManageEmpresas => isContratanteUser;
  bool get canManageUsuarios => isContratanteUser;

  String get roleLabel =>
      isContratanteUser ? 'USUARIO CONTRATANTE' : 'USUARIO CONTRATADO';
}
