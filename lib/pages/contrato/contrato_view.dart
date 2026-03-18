import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/app_profile.dart';
import '../../models/contrato.dart';
import '../../models/drafts.dart';
import '../../models/empresa_contratada.dart';
import '../../models/empresa_contratante.dart';
import '../../models/tipo_contrato.dart';
import '../../supabase_client.dart';
import 'contrato_dialog.dart';

class ContratoView extends StatefulWidget {
  final AppProfile profile;

  const ContratoView({super.key, required this.profile});

  @override
  State<ContratoView> createState() => _ContratoViewState();
}

class _ContratoViewState extends State<ContratoView> {
  final TextEditingController _searchCtrl = TextEditingController();

  List<Contrato> _contratos = [];
  List<Contrato> _filtrados = [];
  List<EmpresaContratante> _empresasContratantes = [];
  List<EmpresaContratada> _empresasContratadas = [];
  List<TipoContrato> _tiposContrato = [];

  bool _loading = true;
  String? _error;
  ContratoStatusFilter _statusFilter = ContratoStatusFilter.todos;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_applyFilter);
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final empresasContratantesData = await supabase
          .from('tb_empresaContratante')
          .select('id, nome, planta, ativo')
          .order('nome');

      final empresasContratadasData = await supabase
          .from('tb_empresaContratada')
          .select('id, nome, ativo')
          .order('nome');

      final tiposData = await supabase
          .from('tb_tipoContrato')
          .select('id, Nome, MaterialVai, MaterialVolta')
          .order('Nome');

      final usuariosData =
          await supabase.from('tb_usuarioContratante').select('id, nome');

      final contratosData = await supabase
          .from('tb_contrato')
          .select('*')
          .order('created_at', ascending: false);

      final empresasContratantes = (empresasContratantesData as List)
          .map((e) => EmpresaContratante.fromMap(e as Map<String, dynamic>))
          .toList();

      final empresasContratadas = (empresasContratadasData as List)
          .map((e) => EmpresaContratada.fromMap(e as Map<String, dynamic>))
          .toList();

      final tiposContrato = (tiposData as List)
          .map((e) => TipoContrato.fromMap(e as Map<String, dynamic>))
          .toList();

      final usuarioNomeById = <String, String>{};
      for (final row in (usuariosData as List)) {
        final m = row as Map<String, dynamic>;
        final id = (m['id'] ?? '').toString();
        if (id.isEmpty) continue;
        usuarioNomeById[id] = (m['nome'] ?? '').toString();
      }

      final contratanteNomeById = <String, String>{
        for (final e in empresasContratantes) e.id: e.nome,
      };
      final contratadaNomeById = <String, String>{
        for (final e in empresasContratadas) e.id: e.nome,
      };
      final tipoNomeById = <String, String>{
        for (final t in tiposContrato) t.id: t.nome,
      };

      final contratos = (contratosData as List)
          .map((e) => Contrato.fromMap(e as Map<String, dynamic>))
          .map(
            (c) => c.copyWith(
              empresaContratanteNome: contratanteNomeById[c.empresaContratanteId],
              empresaContratadaNome: contratadaNomeById[c.empresaContratadaId],
              tipoContratoNome: tipoNomeById[c.tipoContratoId],
              usuarioContratanteRegistroNome:
                  usuarioNomeById[c.usuarioContratanteRegistroId],
            ),
          )
          .toList();

      if (!mounted) return;
      setState(() {
        _empresasContratantes = empresasContratantes;
        _empresasContratadas = empresasContratadas;
        _tiposContrato = tiposContrato;
        _contratos = contratos;
        _filtrados = contratos;
      });
      _applyFilter();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Erro ao carregar contratos: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    if (!mounted) return;
    final termo = _searchCtrl.text.trim().toLowerCase();

    setState(() {
      _filtrados = _contratos.where((c) {
        final matchesStatus = switch (_statusFilter) {
          ContratoStatusFilter.todos => true,
          ContratoStatusFilter.ativos => c.ativo,
          ContratoStatusFilter.inativos => !c.ativo,
        };

        if (!matchesStatus) return false;
        if (termo.isEmpty) return true;

        return (c.empresaContratanteNome ?? '').toLowerCase().contains(termo) ||
            (c.empresaContratadaNome ?? '').toLowerCase().contains(termo) ||
            (c.tipoContratoNome ?? '').toLowerCase().contains(termo) ||
            (c.usuarioContratanteRegistroNome ?? '')
                .toLowerCase()
                .contains(termo) ||
            c.infoRecord.toLowerCase().contains(termo) ||
            c.precoContrato.toStringAsFixed(2).contains(termo) ||
            (c.ativo ? 'ativo' : 'inativo').contains(termo);
      }).toList();
    });
  }

  Future<void> _criarContrato() async {
    final empresasContratantesAtivas =
        _empresasContratantes.where((e) => e.ativo).toList();
    final empresasContratadasAtivas =
        _empresasContratadas.where((e) => e.ativo).toList();

    if (empresasContratantesAtivas.isEmpty ||
        empresasContratadasAtivas.isEmpty ||
        _tiposContrato.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cadastre empresas ativas e tipos de contrato antes de criar um contrato.',
          ),
        ),
      );
      return;
    }

    final draft = await showDialog<ContratoDraft>(
      context: context,
      builder: (_) => ContratoDialog(
        empresasContratantes: empresasContratantesAtivas,
        empresasContratadas: empresasContratadasAtivas,
        tiposContrato: _tiposContrato,
        usuarioRegistroNome: widget.profile.nome,
      ),
    );

    if (draft == null) return;

    try {
      await _insertContrato(draft);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contrato criado com sucesso')),
      );
      await _loadData();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar contrato: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar contrato: $e')),
      );
    }
  }

  Future<void> _editarContrato(Contrato contrato) async {
    final draft = await showDialog<ContratoDraft>(
      context: context,
      builder: (_) => ContratoDialog(
        empresasContratantes: _empresasContratantes,
        empresasContratadas: _empresasContratadas,
        tiposContrato: _tiposContrato,
        usuarioRegistroNome:
            contrato.usuarioContratanteRegistroNome ?? widget.profile.nome,
        contrato: contrato,
      ),
    );

    if (draft == null) return;

    try {
      await supabase
          .from('tb_contrato')
          .update({
            'empresa_contratante_id': draft.empresaContratanteId,
            'empresa_contratada_id': draft.empresaContratadaId,
            'tipo_contrato_id': draft.tipoContratoId,
            'Ativo': draft.ativo,
            'InfoRecord': draft.infoRecord.trim().isEmpty
                ? null
                : draft.infoRecord.trim(),
            'PrecoContrato': draft.precoContrato,
          })
          .eq('id', contrato.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contrato atualizado com sucesso')),
      );
      await _loadData();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar contrato: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar contrato: $e')),
      );
    }
  }

  Future<void> _toggleContratoAtivo(Contrato contrato, bool value) async {
    final previous = contrato.ativo;
    if (!mounted) return;
    setState(() {
      _contratos = _contratos
          .map((c) => c.id == contrato.id ? c.copyWith(ativo: value) : c)
          .toList();
    });
    _applyFilter();

    try {
      await supabase
          .from('tb_contrato')
          .update({'Ativo': value})
          .eq('id', contrato.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Contrato ativado com sucesso'
                : 'Contrato inativado com sucesso',
          ),
        ),
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() {
        _contratos = _contratos
            .map((c) => c.id == contrato.id ? c.copyWith(ativo: previous) : c)
            .toList();
      });
      _applyFilter();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Erro ao alterar status do contrato: ${e.message}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _contratos = _contratos
            .map((c) => c.id == contrato.id ? c.copyWith(ativo: previous) : c)
            .toList();
      });
      _applyFilter();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao alterar status do contrato: $e')),
      );
    }
  }

  Future<void> _insertContrato(ContratoDraft draft) async {
    final infoRecord =
        draft.infoRecord.trim().isEmpty ? null : draft.infoRecord.trim();
    await supabase.from('tb_contrato').insert({
      'empresa_contratante_id': draft.empresaContratanteId,
      'empresa_contratada_id': draft.empresaContratadaId,
      'usuario_contratante_registro_id': widget.profile.id,
      'tipo_contrato_id': draft.tipoContratoId,
      'Ativo': draft.ativo,
      'InfoRecord': infoRecord,
      'PrecoContrato': draft.precoContrato,
    });
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }

  String _statusFilterLabel(ContratoStatusFilter value) {
    switch (value) {
      case ContratoStatusFilter.todos:
        return 'Todos';
      case ContratoStatusFilter.ativos:
        return 'Ativos';
      case ContratoStatusFilter.inativos:
        return 'Inativos';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.profile.isContratanteUser) {
      return const Center(
        child: Text('Sem permissao para acessar contratos.'),
      );
    }

    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;

              if (compact) {
                return Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Buscar contrato',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<ContratoStatusFilter>(
                            value: _statusFilter,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                            ),
                            items: ContratoStatusFilter.values
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(_statusFilterLabel(value)),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              _statusFilter = value;
                              _applyFilter();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: _criarContrato,
                          icon: const Icon(Icons.add_card),
                          label: const Text('Novo contrato'),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Buscar contrato',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<ContratoStatusFilter>(
                      value: _statusFilter,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ContratoStatusFilter.values
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(_statusFilterLabel(value)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        _statusFilter = value;
                        _applyFilter();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _criarContrato,
                    icon: const Icon(Icons.add_card),
                    label: const Text('Novo contrato'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filtrados.isEmpty
                ? const Center(child: Text('Nenhum contrato encontrado'))
                : ListView.separated(
                    itemCount: _filtrados.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final c = _filtrados[index];
                      final tituloContratante =
                          c.empresaContratanteNome ?? '-';
                      final tituloContratada = c.empresaContratadaNome ?? '-';
                      final linhas = <String>[
                        'Tipo: ${c.tipoContratoNome ?? '-'}',
                        'Status: ${c.ativo ? 'Ativo' : 'Inativo'}',
                        'Preco: R\$ ${c.precoContrato.toStringAsFixed(2)}',
                        'Registrado por: ${c.usuarioContratanteRegistroNome ?? c.usuarioContratanteRegistroId}',
                      ];
                      if (c.infoRecord.trim().isNotEmpty) {
                        linhas.add('InfoRecord: ${c.infoRecord}');
                      }
                      if (c.createdAt != null) {
                        linhas.add('Criado em: ${_formatDate(c.createdAt!)}');
                      }

                      return Card(
                        key: ValueKey(c.id),
                        child: ListTile(
                          title: Text(
                            '$tituloContratante x $tituloContratada',
                          ),
                          subtitle: Text(linhas.join('\n')),
                          isThreeLine: true,
                          trailing: SizedBox(
                            width: 104,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  tooltip: 'Editar contrato',
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  onPressed: () => _editarContrato(c),
                                  icon: const Icon(Icons.edit, size: 18),
                                ),
                                Transform.scale(
                                  scale: 0.7,
                                  child: Switch(
                                    value: c.ativo,
                                    onChanged: (value) =>
                                        _toggleContratoAtivo(c, value),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
