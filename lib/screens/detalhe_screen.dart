import 'package:flutter/material.dart';
import '../models/informacao.dart';
import '../services/repositorio.dart';
import 'form_screen.dart';

/// Mostra a informação completa e o histórico de edições.
/// Editar/excluir só aparecem para o autor.
class DetalheScreen extends StatelessWidget {
  final Repositorio repo;
  final Informacao info;
  const DetalheScreen(this.repo, this.info, {super.key});

  /// Formata data como dd/mm/aaaa hh:mm.
  String _data(DateTime d) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} ${dois(d.hour)}:${dois(d.minute)}';
  }

  /// Pede confirmação e remove a informação.
  Future<void> _excluir(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir informação?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true) {
      await repo.remover(info);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Redesenha quando a informação é editada.
    return ListenableBuilder(
      listenable: repo,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          title: Text(info.titulo),
          actions: repo.podeEditar(info)
              ? [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => FormScreen(repo, info: info))),
                  ),
                  IconButton(icon: const Icon(Icons.delete), onPressed: () => _excluir(context)),
                ]
              : null,
        ),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text('${info.categoria.rotulo} • ${info.area}',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text('Por ${info.autor} em ${_data(info.criadoEm)}'),
          Text('Última edição: ${_data(info.atualizadoEm)}'),
          const Divider(height: 32),
          Text(info.conteudo),
          const Divider(height: 32),
          Text('Histórico de edições', style: Theme.of(context).textTheme.titleMedium),
          if (info.edicoes.isEmpty) const Text('Nunca editada.'),
          ...info.edicoes.reversed.map((e) => Text('• ${e.autor} — ${_data(e.data)}')),
        ]),
      ),
    );
  }
}
