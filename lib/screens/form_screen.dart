import 'package:flutter/material.dart';
import '../models/informacao.dart';
import '../services/repositorio.dart';

/// Formulário usado para criar (info == null) ou editar uma informação.
class FormScreen extends StatefulWidget {
  final Repositorio repo;
  final Informacao? info;
  const FormScreen(this.repo, {this.info, super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _chave = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.info?.titulo);
  late final _conteudo = TextEditingController(text: widget.info?.conteudo);
  late final _area = TextEditingController(text: widget.info?.area);
  late Categoria _categoria = widget.info?.categoria ?? Categoria.processo;

  /// Valida os campos obrigatórios e salva (cria ou edita).
  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    final dados = (
      titulo: _titulo.text.trim(),
      conteudo: _conteudo.text.trim(),
      categoria: _categoria,
      area: _area.text.trim(),
    );
    if (widget.info == null) {
      await widget.repo.adicionar(
          titulo: dados.titulo, conteudo: dados.conteudo, categoria: dados.categoria, area: dados.area);
    } else {
      await widget.repo.editar(widget.info!,
          titulo: dados.titulo, conteudo: dados.conteudo, categoria: dados.categoria, area: dados.area);
    }
    if (mounted) Navigator.pop(context);
  }

  /// Validador comum: campo não pode ficar vazio.
  String? _obrigatorio(String? v) => (v == null || v.trim().isEmpty) ? 'Obrigatório' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.info == null ? 'Nova informação' : 'Editar informação')),
      body: Form(
        key: _chave,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: _obrigatorio),
          const SizedBox(height: 12),
          DropdownButtonFormField<Categoria>(
            value: _categoria,
            decoration: const InputDecoration(labelText: 'Categoria'),
            items: Categoria.values
                .map((c) => DropdownMenuItem(value: c, child: Text(c.rotulo)))
                .toList(),
            onChanged: (v) => setState(() => _categoria = v!),
          ),
          const SizedBox(height: 12),
          TextFormField(
              controller: _area,
              decoration: const InputDecoration(labelText: 'Área (ex: Backend, QA)'),
              validator: _obrigatorio),
          const SizedBox(height: 12),
          TextFormField(
              controller: _conteudo,
              decoration: const InputDecoration(labelText: 'Conteúdo'),
              maxLines: 6,
              validator: _obrigatorio),
          const SizedBox(height: 24),
          FilledButton(onPressed: _salvar, child: const Text('Salvar')),
        ]),
      ),
    );
  }
}
