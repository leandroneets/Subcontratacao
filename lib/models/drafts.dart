class EmpresaContratadaDraft {
  final String nome;

  const EmpresaContratadaDraft({required this.nome});
}

class EmpresaContratanteDraft {
  final String nome;
  final String planta;

  const EmpresaContratanteDraft({
    required this.nome,
    required this.planta,
  });
}

class UsuarioContratadoDraft {
  final String nome;
  final String login;
  final bool ativo;
  final String? empresaContratanteId;

  const UsuarioContratadoDraft({
    required this.nome,
    required this.login,
    required this.ativo,
    required this.empresaContratanteId,
  });
}

class ContratoDraft {
  final String empresaContratanteId;
  final String empresaContratadaId;
  final String tipoContratoId;
  final bool ativo;
  final String infoRecord;
  final double precoContrato;

  const ContratoDraft({
    required this.empresaContratanteId,
    required this.empresaContratadaId,
    required this.tipoContratoId,
    required this.ativo,
    required this.infoRecord,
    required this.precoContrato,
  });
}

enum ContratoStatusFilter { todos, ativos, inativos }

class RecebimentoDraft {
  final String fichaColheita;
  final DateTime? horaSaidaCampo;
  final DateTime? horaChegadaPlanta;

  const RecebimentoDraft({
    required this.fichaColheita,
    this.horaSaidaCampo,
    this.horaChegadaPlanta,
  });
}
