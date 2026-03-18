import 'package:flutter/material.dart';

import '../models/app_profile.dart';
import '../pages/contrato/contrato_view.dart';
import '../pages/empresas/empresas_contratadas_view.dart';
import '../pages/home/home_view.dart';
import '../pages/minha_empresa/minha_empresa_view.dart';
import '../pages/recebimento/recebimento_view.dart';
import '../pages/usuarios/usuarios_contratados_view.dart';
import '../supabase_client.dart';

class AppShell extends StatefulWidget {
  final AppProfile profile;

  const AppShell({super.key, required this.profile});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppPage current = AppPage.home;

  // True when at least one active ESPIGA contract exists.
  bool _hasEspiga = false;

  @override
  void initState() {
    super.initState();
    _checkEspiga();
  }

  /// Checks whether any active contract of tipo "ESPIGA" exists.
  /// If yes, the Recebimento nav item is shown.
  Future<void> _checkEspiga() async {
    try {
      // 1. Find the ESPIGA tipo_contrato id.
      final tipoData = await supabase
          .from('tb_tipoContrato')
          .select('id')
          .eq('Nome', 'ESPIGA')
          .maybeSingle();

      if (tipoData == null) return; // No ESPIGA type registered yet.

      // 2. Check if any active contract uses it.
      final contrato = await supabase
          .from('tb_contrato')
          .select('id')
          .eq('tipo_contrato_id', tipoData['id'] as String)
          .eq('Ativo', true)
          .limit(1)
          .maybeSingle();

      if (!mounted) return;
      setState(() => _hasEspiga = contrato != null);
    } catch (_) {
      // If the check fails for any reason, simply don't show the item.
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  List<_NavItem> buildNavItems(AppProfile p) {
    final items = <_NavItem>[
      _NavItem(AppPage.home, 'Inicio', Icons.home),
    ];

    if (p.canManageEmpresas) {
      items.add(_NavItem(AppPage.empresas, 'Empresas', Icons.apartment));
    }
    if (p.canManageUsuarios) {
      items.add(_NavItem(AppPage.usuarios, 'Usuarios', Icons.people));
    }

    items.add(_NavItem(AppPage.minhaEmpresa, 'MinhaEmpresa', Icons.business));
    if (p.isContratanteUser) {
      items.add(_NavItem(AppPage.contrato, 'Contrato', Icons.description));
    }

    if (_hasEspiga) {
      items.add(
        _NavItem(AppPage.recebimento, 'Recebimento', Icons.agriculture),
      );
    }

    return items;
  }

  String pageTitle() {
    switch (current) {
      case AppPage.home:
        return 'Inicio';
      case AppPage.empresas:
        return 'Empresas';
      case AppPage.usuarios:
        return 'Usuarios';
      case AppPage.minhaEmpresa:
        return 'MinhaEmpresa';
      case AppPage.contrato:
        return 'Contrato';
      case AppPage.recebimento:
        return 'Recebimento';
    }
  }

  Widget pageBody() {
    switch (current) {
      case AppPage.home:
        return HomeView(profile: widget.profile);
      case AppPage.empresas:
        return EmpresasContratadasView(profile: widget.profile);
      case AppPage.usuarios:
        return UsuariosContratadosView(profile: widget.profile);
      case AppPage.minhaEmpresa:
        return MinhaEmpresaView(
          profile: widget.profile,
          onGoToUsuarios: widget.profile.canManageUsuarios
              ? () => setState(() => current = AppPage.usuarios)
              : null,
        );
      case AppPage.contrato:
        return ContratoView(profile: widget.profile);
      case AppPage.recebimento:
        return const RecebimentoView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = buildNavItems(widget.profile);

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle()),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.profile.nome,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.profile.login),
                    const SizedBox(height: 6),
                    Text(widget.profile.roleLabel),
                  ],
                ),
              ),
              for (final it in items)
                ListTile(
                  leading: Icon(it.icon),
                  title: Text(it.label),
                  selected: current == it.page,
                  onTap: () {
                    setState(() => current = it.page);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        ),
      ),
      body: pageBody(),
    );
  }
}

class _NavItem {
  final AppPage page;
  final String label;
  final IconData icon;

  _NavItem(this.page, this.label, this.icon);
}
