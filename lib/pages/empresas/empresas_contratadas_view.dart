import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/app_profile.dart';
import '../../models/drafts.dart';
import '../../models/empresa_contratada.dart';
import '../../supabase_client.dart';
import '../../widgets/dialogs/empresa_contratada_dialog.dart';

class EmpresasContratadasView extends StatefulWidget {
  final AppProfile profile;

  const EmpresasContratadasView({super.key, required this.profile});

  @override
  State<EmpresasContratadasView> createState() =>
      _EmpresasContratadasViewState();
}

class _EmpresasContratadasViewState extends State<EmpresasContratadasView> {
  final TextEditingController _searchCtrl = TextEditingController();

  List<EmpresaContratada> _empresas = [];
  List<EmpresaContratada> _filtradas = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_applyFilter);
    _loadEmpresas();
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadEmpresas() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await supabase
          .from('tb_empresaContratada')
          .select('id, nome, ativo, created_at, updated_at')
          .order('nome');

      final lista = (data as List)
          .map((e) => EmpresaContratada.fromMap(e as Map<String, dynamic>))
          .toList();

      if (!mounted) return;
      setState(() {
        _empresas = lista;
        _filtradas = lista;
      });
      _applyFilter();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Erro ao carregar empresas: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    if (!mounted) return;
    final termo = _searchCtrl.text.trim().toLowerCase();

    setState(() {
      if (termo.isEmpty) {
        _filtradas = List.from(_empresas);
      } else {
        _filtradas = _empresas
            .where((e) => e.nome.toLowerCase().contains(termo))
            .toList();
      }
    });
  }

  Future<void> _criarEmpresa() async {
    final draft = await showDialog<EmpresaContratadaDraft>(
      context: context,
      builder: (_) => const EmpresaContratadaDialog(),
    );

    if (draft == null) return;

    try {
      await supabase.from('tb_empresaContratada').insert({
        'nome': draft.nome.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Empresa contratada criada com sucesso')),
      );
      await _loadEmpresas();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar empresa: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar empresa: $e')),
      );
    }
  }

  Future<void> _editarEmpresa(EmpresaContratada empresa) async {
    final draft = await showDialog<EmpresaContratadaDraft>(
      context: context,
      builder: (_) => EmpresaContratadaDialog(empresa: empresa),
    );

    if (draft == null) return;

    try {
      await supabase
          .from('tb_empresaContratada')
          .update({'nome': draft.nome.trim()})
          .eq('id', empresa.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Empresa contratada atualizada com sucesso'),
        ),
      );
      await _loadEmpresas();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar empresa: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar empresa: $e')),
      );
    }
  }

  Future<void> _alterarStatus(EmpresaContratada empresa) async {
    try {
      await supabase
          .from('tb_empresaContratada')
          .update({'ativo': !empresa.ativo})
          .eq('id', empresa.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !empresa.ativo
                ? 'Empresa ativada com sucesso'
                : 'Empresa inativada com sucesso',
          ),
        ),
      );
      await _loadEmpresas();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao alterar status: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao alterar status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.profile.canManageEmpresas) {
      return const Center(
        child: Text('Sem permissao para gerenciar empresas contratadas.'),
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
              onPressed: _loadEmpresas,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Buscar empresa contratada',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _criarEmpresa,
                icon: const Icon(Icons.add),
                label: const Text('Nova empresa'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filtradas.isEmpty
                ? const Center(child: Text('Nenhuma empresa encontrada'))
                : ListView.separated(
                    itemCount: _filtradas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final empresa = _filtradas[index];
                      return Card(
                        child: ListTile(
                          title: Text(empresa.nome),
                          subtitle:
                              Text(empresa.ativo ? 'Ativa' : 'Inativa'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'editar') {
                                _editarEmpresa(empresa);
                              } else if (value == 'status') {
                                _alterarStatus(empresa);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'editar',
                                child: Text('Editar'),
                              ),
                              PopupMenuItem(
                                value: 'status',
                                child: Text(
                                  empresa.ativo ? 'Inativar' : 'Ativar',
                                ),
                              ),
                            ],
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
