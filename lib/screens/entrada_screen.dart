import 'package:flutter/material.dart';
import '../services/repositorio.dart';

/// Pede o nome do usuário, para identificar quem registra cada informação.
class EntradaScreen extends StatefulWidget {
  final Repositorio repo;
  const EntradaScreen(this.repo, {super.key});

  @override
  State<EntradaScreen> createState() => _EntradaScreenState();
}

class _EntradaScreenState extends State<EntradaScreen> {
  final _nome = TextEditingController();

  /// Confirma o nome e entra no app (ignora nome vazio).
  void _entrar() {
    if (_nome.text.trim().isNotEmpty) widget.repo.entrar(_nome.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Unify', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 8),
            const Text('Informação da equipe, num só lugar.'),
            const SizedBox(height: 32),
            TextField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Seu nome', border: OutlineInputBorder()),
              onSubmitted: (_) => _entrar(),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _entrar, child: const Text('Entrar')),
          ]),
        ),
      ),
    );
  }
}
