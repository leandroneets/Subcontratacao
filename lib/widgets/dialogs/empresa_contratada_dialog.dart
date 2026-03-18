import 'package:flutter/material.dart';

import '../../models/drafts.dart';
import '../../models/empresa_contratada.dart';

class EmpresaContratadaDialog extends StatefulWidget {
  final EmpresaContratada? empresa;

  const EmpresaContratadaDialog({super.key, this.empresa});

  @override
  State<EmpresaContratadaDialog> createState() =>
      _EmpresaContratadaDialogState();
}

class _EmpresaContratadaDialogState extends State<EmpresaContratadaDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nomeCtrl;

  @override
  void initState() {
    super.initState();
    nomeCtrl = TextEditingController(text: widget.empresa?.nome ?? '');
  }

  @override
  void dispose() {
    nomeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.empresa == null
            ? 'Nova empresa contratada'
            : 'Editar empresa contratada',
      ),
      content: Form(
        key: formKey,
        child: SizedBox(
          width: 420,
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
            ],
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
              EmpresaContratadaDraft(nome: nomeCtrl.text.trim()),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
