import 'package:flutter/material.dart';

import '../../models/contrato.dart';
import '../../models/drafts.dart';
import '../../models/empresa_contratada.dart';
import '../../models/empresa_contratante.dart';
import '../../models/tipo_contrato.dart';

class ContratoDialog extends StatefulWidget {
  final List<EmpresaContratante> empresasContratantes;
  final List<EmpresaContratada> empresasContratadas;
  final List<TipoContrato> tiposContrato;
  final String usuarioRegistroNome;
  final Contrato? contrato;

  const ContratoDialog({
    super.key,
    required this.empresasContratantes,
    required this.empresasContratadas,
    required this.tiposContrato,
    required this.usuarioRegistroNome,
    this.contrato,
  });

  @override
  State<ContratoDialog> createState() => _ContratoDialogState();
}

class _ContratoDialogState extends State<ContratoDialog> {
  final formKey = GlobalKey<FormState>();
  final infoRecordCtrl = TextEditingController();
  final precoCtrl = TextEditingController();

  String? empresaContratanteId;
  String? empresaContratadaId;
  String? tipoContratoId;
  bool ativo = true;

  bool get isEditing => widget.contrato != null;

  TipoContrato? get _tipoSelecionado {
    for (final tipo in widget.tiposContrato) {
      if (tipo.id == tipoContratoId) return tipo;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final contrato = widget.contrato!;
      empresaContratanteId = contrato.empresaContratanteId;
      empresaContratadaId = contrato.empresaContratadaId;
      tipoContratoId = contrato.tipoContratoId;
      ativo = contrato.ativo;
      infoRecordCtrl.text = contrato.infoRecord;
      precoCtrl.text = contrato.precoContrato.toStringAsFixed(2);
    } else if (widget.empresasContratantes.isNotEmpty) {
      empresaContratanteId = widget.empresasContratantes.first.id;
    }
    if (!isEditing && widget.empresasContratadas.isNotEmpty) {
      empresaContratadaId = widget.empresasContratadas.first.id;
    }
    if (!isEditing && widget.tiposContrato.isNotEmpty) {
      tipoContratoId = widget.tiposContrato.first.id;
    }
  }

  @override
  void dispose() {
    infoRecordCtrl.dispose();
    precoCtrl.dispose();
    super.dispose();
  }

  double? _parsePreco(String input) {
    var normalized = input.trim().replaceAll('R\$', '').replaceAll(' ', '');
    if (normalized.isEmpty) return null;

    if (normalized.contains(',') && normalized.contains('.')) {
      normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
    } else if (normalized.contains(',')) {
      normalized = normalized.replaceAll(',', '.');
    }

    return double.tryParse(normalized);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEditing ? 'Editar contrato' : 'Novo contrato'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Usuario registro: ${widget.usuarioRegistroNome}',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: empresaContratanteId,
                  decoration: const InputDecoration(
                    labelText: 'Empresa contratante',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.empresasContratantes
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e.id,
                          child: Text('${e.nome} (${e.planta})'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => empresaContratanteId = v),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Selecione a empresa contratante';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: empresaContratadaId,
                  decoration: const InputDecoration(
                    labelText: 'Empresa contratada',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.empresasContratadas
                      .map(
                        (e) => DropdownMenuItem<String>(
                          value: e.id,
                          child: Text(e.nome),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => empresaContratadaId = v),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Selecione a empresa contratada';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: tipoContratoId,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de contrato',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.tiposContrato
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t.id,
                          child: Text(t.nome),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setState(() => tipoContratoId = v),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Selecione o tipo de contrato';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _ReadOnlyField(
                  label: 'MaterialVai',
                  value: _tipoSelecionado?.materialVai ?? '',
                ),
                const SizedBox(height: 12),
                _ReadOnlyField(
                  label: 'MaterialVolta',
                  value: _tipoSelecionado?.materialVolta ?? '',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: precoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: false,
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Preco do contrato',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final preco = _parsePreco(value ?? '');
                    if (preco == null) return 'Informe um preco valido';
                    if (preco < 0) {
                      return 'Preco deve ser maior ou igual a zero';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: infoRecordCtrl,
                  maxLength: 250,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'InfoRecord',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Contrato ativo'),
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
            final preco = _parsePreco(precoCtrl.text);
            if (preco == null) return;
            Navigator.of(context).pop(
              ContratoDraft(
                empresaContratanteId: empresaContratanteId!,
                empresaContratadaId: empresaContratadaId!,
                tipoContratoId: tipoContratoId!,
                ativo: ativo,
                infoRecord: infoRecordCtrl.text.trim(),
                precoContrato: preco,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;

  const _ReadOnlyField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      child: Text(value.isEmpty ? '-' : value),
    );
  }
}
