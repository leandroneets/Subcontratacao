import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/app_profile.dart';
import '../../models/drafts.dart';
import '../../models/empresa_contratada.dart';
import '../../models/usuario_contratado.dart';
import '../../supabase_client.dart';
import '../../widgets/dialogs/usuario_contratado_dialog.dart';

class UsuariosContratadosView extends StatefulWidget {
  final AppProfile profile;

  const UsuariosContratadosView({super.key, required this.profile});

  @override
  State<UsuariosContratadosView> createState() =>
      _UsuariosContratadosViewState();
}

class _UsuariosContratadosViewState extends State<UsuariosContratadosView> {
  final TextEditingController _searchCtrl = TextEditingController();

  List<UsuarioContratado> _usuarios = [];
  List<UsuarioContratado> _filtrados = [];
  List<EmpresaContratada> _empresasContratadas = [];

  bool _loading = true;
  String? _error;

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
      final empresasData = await supabase
          .from('tb_empresaContratada')
          .select('id, nome, ativo')
          .order('nome');

      final empresas = (empresasData as List)
          .map((e) => EmpresaContratada.fromMap(e as Map<String, dynamic>))
          .toList();

      final usersData = await supabase
          .from('tb_usuarioContratado')
          .select('id, nome, login, ativo, empresa_contratada_id')
          .order('nome');

      final empresaNomeById = <String, String>{
        for (final e in empresas) e.id: e.nome,
      };

      final usuarios = (usersData as List).map((row) {
        final m = Map<String, dynamic>.from(row as Map<String, dynamic>);
        final empresaId = m['empresa_contratada_id'] as String?;
        m['empresa_contratada_nome'] =
            empresaId == null ? null : empresaNomeById[empresaId];
        return UsuarioContratado.fromMap(m);
      }).toList();

      if (!mounted) return;
      setState(() {
        _empresasContratadas = empresas;
        _usuarios = usuarios;
        _filtrados = usuarios;
      });
      _applyFilter();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Erro ao carregar usuarios: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    if (!mounted) return;
    final termo = _searchCtrl.text.trim().toLowerCase();

    setState(() {
      if (termo.isEmpty) {
        _filtrados = List.from(_usuarios);
      } else {
        _filtrados = _usuarios.where((u) {
          return u.nome.toLowerCase().contains(termo) ||
              u.login.toLowerCase().contains(termo) ||
              (u.empresaContratanteNome ?? '').toLowerCase().contains(termo);
        }).toList();
      }
    });
  }

  Future<void> _criarUsuario() async {
    final draft = await showDialog<UsuarioContratadoDraft>(
      context: context,
      builder: (_) => UsuarioContratadoDialog(
        empresas: _empresasContratadas.where((e) => e.ativo).toList(),
      ),
    );

    if (draft == null) return;

    try {
      final session = supabase.auth.currentSession;
      if (session == null) {
        throw Exception('Sessao invalida. Faca login novamente.');
      }

      final response = await http.post(
        Uri.parse('$supabaseUrl/functions/v1/invite-user'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $supabaseAnonKey',
          'apikey': supabaseAnonKey,
          'x-user-jwt': session.accessToken,
        },
        body: jsonEncode({
          'nome': draft.nome.trim(),
          'login': draft.login.trim().toLowerCase(),
          'empresa_contratada_id': draft.empresaContratanteId,
          'ativo': draft.ativo,
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String msg = 'Erro ao convidar usuario';
        try {
          final body = jsonDecode(response.body);
          if (body is Map<String, dynamic>) {
            msg = (body['error'] ?? body['message'] ?? msg).toString();
          }
        } catch (_) {
          if (response.body.isNotEmpty) msg = response.body;
        }
        throw Exception(msg);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuario criado e convite enviado por email.'),
        ),
      );
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar usuario: $e')),
      );
    }
  }

  Future<void> _editarUsuario(UsuarioContratado usuario) async {
    final draft = await showDialog<UsuarioContratadoDraft>(
      context: context,
      builder: (_) => UsuarioContratadoDialog(
        empresas: _empresasContratadas.where((e) => e.ativo).toList(),
        usuario: usuario,
      ),
    );

    if (draft == null) return;

    try {
      await supabase
          .from('tb_usuarioContratado')
          .update({
            'nome': draft.nome.trim(),
            'ativo': draft.ativo,
            'empresa_contratada_id': draft.empresaContratanteId,
          })
          .eq('id', usuario.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario atualizado com sucesso')),
      );
      await _loadData();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar usuario: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar usuario: $e')),
      );
    }
  }

  Future<void> _toggleAtivo(UsuarioContratado usuario) async {
    try {
      await supabase
          .from('tb_usuarioContratado')
          .update({'ativo': !usuario.ativo})
          .eq('id', usuario.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !usuario.ativo
                ? 'Usuario ativado com sucesso'
                : 'Usuario inativado com sucesso',
          ),
        ),
      );
      await _loadData();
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
    if (!widget.profile.canManageUsuarios) {
      return const Center(
        child: Text('Sem permissao para gerenciar usuarios.'),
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
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Buscar usuario',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _criarUsuario,
                icon: const Icon(Icons.person_add),
                label: const Text('Novo usuario'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filtrados.isEmpty
                ? const Center(child: Text('Nenhum usuario encontrado'))
                : ListView.separated(
                    itemCount: _filtrados.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final u = _filtrados[index];
                      return Card(
                        child: ListTile(
                          title: Text(u.nome),
                          subtitle: Text(
                            '${u.login}\n${u.empresaContratanteNome ?? '-'}',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'editar') {
                                _editarUsuario(u);
                              } else if (value == 'status') {
                                _toggleAtivo(u);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'editar',
                                child: Text('Editar'),
                              ),
                              PopupMenuItem(
                                value: 'status',
                                child: Text(u.ativo ? 'Inativar' : 'Ativar'),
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
