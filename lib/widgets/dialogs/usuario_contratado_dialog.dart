import 'package:flutter/material.dart';

import '../../models/drafts.dart';
import '../../models/empresa_contratada.dart';
import '../../models/usuario_contratado.dart';

class UsuarioContratadoDialog extends StatefulWidget {
  final List<EmpresaContratada> empresas;
  final UsuarioContratado? usuario;

  const UsuarioContratadoDialog({
    super.key,
    required this.empresas,
    this.usuario,
  });

  @override
  State<UsuarioContratadoDialog> createState() =>
      _UsuarioContratadoDialogState();
}

class _UsuarioContratadoDialogState extends State<UsuarioContratadoDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nomeCtrl;
  late final TextEditingController loginCtrl;

  late bool ativo;
  String? empresaContratanteId;

  bool get isEditing => widget.usuario != null;

  @override
  void initState() {
    super.initState();
    nomeCtrl = TextEditingController(text: widget.usuario?.nome ?? '');
    loginCtrl = TextEditingController(text: widget.usuario?.login ?? '');
    ativo = widget.usuario?.ativo ?? true;
    empresaContratanteId = widget.usuario?.empresaContratanteId;

    if (empresaContratanteId == null && widget.empresas.isNotEmpty) {
      empresaContratanteId = widget.empresas.first.id;
    }
  }

  @override
  void dispose() {
    nomeCtrl.dispose();
    loginCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        isEditing ? 'Editar usuario contratado' : 'Novo usuario contratado',
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Informe o nome';
                    if (v.length < 2) return 'Nome muito curto';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: loginCtrl,
                  enabled: !isEditing,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email (login)',
                    border: const OutlineInputBorder(),
                    helperText: isEditing
                        ? 'Login nao pode ser alterado'
                        : 'Convite sera enviado por email',
                  ),
                  validator: (value) {
                    if (isEditing) return null;
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Informe o email';
                    if (!v.contains('@')) return 'Email invalido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: empresaContratanteId,
                  decoration: const InputDecoration(
                    labelText: 'Empresa contratada vinculada',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.empresas
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e.id,
                          child: Text(e.nome),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => empresaContratanteId = v),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Selecione a empresa contratada';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Usuario ativo'),
                  value: ativo,
                  onChanged: (v) => setState(() => ativo = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              UsuarioContratadoDraft(
                nome: nomeCtrl.text.trim(),
                login: loginCtrl.text.trim().toLowerCase(),
                ativo: ativo,
                empresaContratanteId: empresaContratanteId,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
