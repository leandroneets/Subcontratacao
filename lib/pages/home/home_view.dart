import 'package:flutter/material.dart';

import '../../models/app_profile.dart';
import '../../supabase_client.dart';

class HomeView extends StatelessWidget {
  final AppProfile profile;

  const HomeView({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? '';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Logado como: $email'),
          const SizedBox(height: 8),
          Text('Nome: ${profile.nome}'),
          const SizedBox(height: 8),
          Text('Perfil: ${profile.roleLabel}'),
          const SizedBox(height: 8),
          Text('Ativo: ${profile.ativo ? 'Sim' : 'Nao'}'),
          if (profile.empresaContratanteNome != null) ...[
            const SizedBox(height: 8),
            Text('Empresa vinculada: ${profile.empresaContratanteNome}'),
          ],
        ],
      ),
    );
  }
}
