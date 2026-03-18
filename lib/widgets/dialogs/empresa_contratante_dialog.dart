import 'package:flutter/material.dart';

import '../../models/drafts.dart';

class EmpresaContratanteDialog extends StatefulWidget {
  const EmpresaContratanteDialog({super.key});

  @override
  State<EmpresaContratanteDialog> createState() =>
      _EmpresaContratanteDialogState();
}

class _EmpresaContratanteDialogState extends State<EmpresaContratanteDialog> {
  final formKey = GlobalKey<FormState>();
  final nomeCtrl = TextEditingController();
  final plantaCtrl = TextEditingController();

  @override
  void dispose() {
    nomeCtrl.dispose();
    plantaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova empresa contratante'),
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
              const SizedBox(height: 12),
              TextFormField(
                controller: plantaCtrl,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'Planta (ate 4)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Informe a planta';
                  if (v.length > 4) return 'Maximo 4 caracteres';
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
              EmpresaContratanteDraft(
                nome: nomeCtrl.text.trim(),
                planta: plantaCtrl.text.trim().toUpperCase(),
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
