import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/drafts.dart';
import '../../models/recebimento.dart';
import '../../supabase_client.dart';

class RecebimentoView extends StatefulWidget {
  const RecebimentoView({super.key});

  @override
  State<RecebimentoView> createState() => _RecebimentoViewState();
}

class _RecebimentoViewState extends State<RecebimentoView> {
  final TextEditingController _searchCtrl = TextEditingController();

  List<Recebimento> _recebimentos = [];
  List<Recebimento> _filtrados = [];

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
      final data = await supabase
          .from('tb_recebimento')
          .select('*')
          .order('created_at', ascending: false);

      final lista = (data as List)
          .map((e) => Recebimento.fromMap(e as Map<String, dynamic>))
          .toList();

      if (!mounted) return;
      setState(() {
        _recebimentos = lista;
        _filtrados = lista;
      });
      _applyFilter();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Erro ao carregar recebimentos: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    if (!mounted) return;
    final termo = _searchCtrl.text.trim().toLowerCase();

    setState(() {
      if (termo.isEmpty) {
        _filtrados = List.from(_recebimentos);
      } else {
        _filtrados = _recebimentos
            .where((r) => r.fichaColheita.toLowerCase().contains(termo))
            .toList();
      }
    });
  }

  Future<void> _criar() async {
    final draft = await showDialog<RecebimentoDraft>(
      context: context,
      builder: (_) => const RecebimentoDialog(),
    );

    if (draft == null) return;

    try {
      await supabase.from('tb_recebimento').insert({
        'FichaColheita': draft.fichaColheita.trim(),
        if (draft.horaSaidaCampo != null)
          'HoraSaidaCampo': draft.horaSaidaCampo!.toUtc().toIso8601String(),
        if (draft.horaChegadaPlanta != null)
          'HoraChegadaPlanta':
              draft.horaChegadaPlanta!.toUtc().toIso8601String(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recebimento criado com sucesso')),
      );
      await _loadData();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final msg = e.message.contains('unique') || e.code == '23505'
          ? 'Ficha de colheita "${draft.fichaColheita}" ja existe.'
          : 'Erro ao criar recebimento: ${e.message}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar recebimento: $e')),
      );
    }
  }

  Future<void> _editar(Recebimento recebimento) async {
    final draft = await showDialog<RecebimentoDraft>(
      context: context,
      builder: (_) => RecebimentoDialog(recebimento: recebimento),
    );

    if (draft == null) return;

    try {
      await supabase.from('tb_recebimento').update({
        'FichaColheita': draft.fichaColheita.trim(),
        'HoraSaidaCampo': draft.horaSaidaCampo?.toUtc().toIso8601String(),
        'HoraChegadaPlanta':
            draft.horaChegadaPlanta?.toUtc().toIso8601String(),
      }).eq('id', recebimento.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recebimento atualizado com sucesso')),
      );
      await _loadData();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final msg = e.message.contains('unique') || e.code == '23505'
          ? 'Ficha de colheita "${draft.fichaColheita}" ja existe.'
          : 'Erro ao editar recebimento: ${e.message}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao editar recebimento: $e')),
      );
    }
  }

  String _fmtDateTime(DateTime? value) {
    if (value == null) return '-';
    final local = value.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m/${local.year} $h:$min';
  }

  @override
  Widget build(BuildContext context) {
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
                    labelText: 'Buscar por ficha de colheita',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _criar,
                icon: const Icon(Icons.add),
                label: const Text('Novo recebimento'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filtrados.isEmpty
                ? const Center(child: Text('Nenhum recebimento encontrado'))
                : ListView.separated(
                    itemCount: _filtrados.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final r = _filtrados[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.agriculture),
                          title: Text(
                            r.fichaColheita,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Saida campo: ${_fmtDateTime(r.horaSaidaCampo)}'),
                              Text('Chegada planta: ${_fmtDateTime(r.horaChegadaPlanta)}'),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            tooltip: 'Editar',
                            icon: const Icon(Icons.edit),
                            onPressed: () => _editar(r),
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

// ─── Dialog ────────────────────────────────────────────────────────────────────

class RecebimentoDialog extends StatefulWidget {
  final Recebimento? recebimento;

  const RecebimentoDialog({super.key, this.recebimento});

  @override
  State<RecebimentoDialog> createState() => _RecebimentoDialogState();
}

class _RecebimentoDialogState extends State<RecebimentoDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController fichaCtrl;

  DateTime? horaSaidaCampo;
  DateTime? horaChegadaPlanta;

  bool get isEditing => widget.recebimento != null;

  @override
  void initState() {
    super.initState();
    fichaCtrl = TextEditingController(
      text: widget.recebimento?.fichaColheita ?? '',
    );
    horaSaidaCampo = widget.recebimento?.horaSaidaCampo;
    horaChegadaPlanta = widget.recebimento?.horaChegadaPlanta;
  }

  @override
  void dispose() {
    fichaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(
    BuildContext context, {
    required DateTime? current,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final now = DateTime.now();
    final initialDate = current ?? now;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (time == null) return;

    onPicked(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  String _fmtDateTime(DateTime? value) {
    if (value == null) return 'Nao informado';
    final d = value.day.toString().padLeft(2, '0');
    final m = value.month.toString().padLeft(2, '0');
    final h = value.hour.toString().padLeft(2, '0');
    final min = value.minute.toString().padLeft(2, '0');
    return '$d/$m/${value.year} $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEditing ? 'Editar recebimento' : 'Novo recebimento'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: fichaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Ficha de Colheita',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Informe a ficha de colheita';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // HoraSaidaCampo
                const Text(
                  'Hora Saida Campo',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.access_time, size: 18),
                        label: Text(_fmtDateTime(horaSaidaCampo)),
                        onPressed: () => _pickDateTime(
                          context,
                          current: horaSaidaCampo,
                          onPicked: (v) => setState(() => horaSaidaCampo = v),
                        ),
                      ),
                    ),
                    if (horaSaidaCampo != null)
                      IconButton(
                        tooltip: 'Limpar',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () =>
                            setState(() => horaSaidaCampo = null),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // HoraChegadaPlanta
                const Text(
                  'Hora Chegada Planta',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.access_time, size: 18),
                        label: Text(_fmtDateTime(horaChegadaPlanta)),
                        onPressed: () => _pickDateTime(
                          context,
                          current: horaChegadaPlanta,
                          onPicked: (v) =>
                              setState(() => horaChegadaPlanta = v),
                        ),
                      ),
                    ),
                    if (horaChegadaPlanta != null)
                      IconButton(
                        tooltip: 'Limpar',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () =>
                            setState(() => horaChegadaPlanta = null),
                      ),
                  ],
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
              RecebimentoDraft(
                fichaColheita: fichaCtrl.text.trim(),
                horaSaidaCampo: horaSaidaCampo,
                horaChegadaPlanta: horaChegadaPlanta,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
