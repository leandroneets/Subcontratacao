import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/app_profile.dart';
import '../../models/drafts.dart';
import '../../models/empresa_contratante.dart';
import '../../supabase_client.dart';
import '../../widgets/dialogs/empresa_contratante_dialog.dart';

class MinhaEmpresaView extends StatefulWidget {
  final AppProfile profile;
  final VoidCallback? onGoToUsuarios;

  const MinhaEmpresaView({
    super.key,
    required this.profile,
    this.onGoToUsuarios,
  });

  @override
  State<MinhaEmpresaView> createState() => _MinhaEmpresaViewState();
}

class _MinhaEmpresaViewState extends State<MinhaEmpresaView> {
  bool _loading = true;
  String? _error;
  List<EmpresaContratante> _empresas = [];

  @override
  void initState() {
    super.initState();
    _loadEmpresasContratantes();
  }

  Future<void> _loadEmpresasContratantes() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await supabase
          .from('tb_empresaContratante')
          .select('id, nome, planta, ativo, created_at, updated_at')
          .order('nome');

      final lista = (data as List)
          .map((e) => EmpresaContratante.fromMap(e as Map<String, dynamic>))
          .toList();

      if (!mounted) return;
      setState(() => _empresas = lista);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Erro ao carregar empresas contratantes: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _criarEmpresaContratante() async {
    final draft = await showDialog<EmpresaContratanteDraft>(
      context: context,
      builder: (_) => const EmpresaContratanteDialog(),
    );

    if (draft == null) return;

    try {
      await supabase.from('tb_empresaContratante').insert({
        'nome': draft.nome.trim(),
        'planta': draft.planta.trim().toUpperCase(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Empresa contratante criada com sucesso'),
        ),
      );
      await _loadEmpresasContratantes();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao criar empresa contratante: ${e.message}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar empresa contratante: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.profile.isContratanteUser) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Empresa vinculada: ${widget.profile.empresaContratanteNome ?? '-'}',
            ),
            const SizedBox(height: 8),
            Text(
              'Status: ${widget.profile.ativo ? 'Ativo' : 'Inativo'}',
            ),
          ],
        ),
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
              onPressed: _loadEmpresasContratantes,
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
              const Expanded(
                child: Text(
                  'Empresas contratantes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _criarEmpresaContratante,
                icon: const Icon(Icons.add_business),
                label: const Text('Cadastrar empresa'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _empresas.isEmpty
                ? const Center(
                    child: Text('Nenhuma empresa contratante cadastrada'),
                  )
                : ListView.separated(
                    itemCount: _empresas.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final e = _empresas[index];
                      return Card(
                        child: ListTile(
                          title: Text(e.nome),
                          subtitle: Text(
                            'Planta: ${e.planta} - ${e.ativo ? 'Ativa' : 'Inativa'}',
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
