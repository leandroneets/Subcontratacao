import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/app_profile.dart';
import '../../supabase_client.dart';
import '../../widgets/app_shell.dart';

class BootPage extends StatefulWidget {
  const BootPage({super.key});

  @override
  State<BootPage> createState() => _BootPageState();
}

class _BootPageState extends State<BootPage> {
  AppProfile? profile;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final uid = supabase.auth.currentUser!.id;

      final contratanteData = await supabase
          .from('tb_usuarioContratante')
          .select('id, nome, login, ativo')
          .eq('id', uid)
          .maybeSingle();

      if (contratanteData != null) {
        if (!mounted) return;
        setState(
          () => profile = AppProfile(
            id: contratanteData['id'] as String,
            nome: (contratanteData['nome'] ?? '') as String,
            login: (contratanteData['login'] ?? '') as String,
            ativo: (contratanteData['ativo'] ?? true) as bool,
            kind: ProfileKind.contratante,
          ),
        );
        return;
      }

      final contratadoData = await supabase
          .from('tb_usuarioContratado')
          .select('id, nome, login, ativo, empresa_contratada_id')
          .eq('id', uid)
          .maybeSingle();

      if (contratadoData != null) {
        final empresaId = contratadoData['empresa_contratada_id'] as String?;
        String? empresaNome;

        if (empresaId != null) {
          final empresaData = await supabase
              .from('tb_empresaContratada')
              .select('nome')
              .eq('id', empresaId)
              .maybeSingle();
          empresaNome = empresaData?['nome'] as String?;
        }

        if (!mounted) return;
        setState(
          () => profile = AppProfile(
            id: contratadoData['id'] as String,
            nome: (contratadoData['nome'] ?? '') as String,
            login: (contratadoData['login'] ?? '') as String,
            ativo: (contratadoData['ativo'] ?? true) as bool,
            kind: ProfileKind.contratado,
            empresaContratanteId: empresaId,
            empresaContratanteNome: empresaNome,
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        error =
            'Usuario nao encontrado em tb_usuarioContratante/tb_usuarioContratado. Cadastre no Supabase primeiro.';
      });
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'Erro ao carregar perfil: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Erro')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: loadProfile,
                    child: const Text('Tentar de novo'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: logout,
                    child: const Text('Sair'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return AppShell(profile: profile!);
  }
}
