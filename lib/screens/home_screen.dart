import 'package:flutter/material.dart';
import '../models/informacao.dart';
import '../services/repositorio.dart';
import 'detalhe_screen.dart';
import 'form_screen.dart';

/// Tela principal: busca, filtros e lista de informações da equipe.
class HomeScreen extends StatefulWidget {
  final Repositorio repo;
  const HomeScreen(this.repo, {super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _busca = '';
  Categoria? _categoria;
  String? _area;
  String? _autor;

  /// Abre a tela de criação.
  void _novo() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => FormScreen(widget.repo)));

  /// Abre os detalhes de uma informação.
  void _abrir(Informacao i) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => DetalheScreen(widget.repo, i)));

  /// Dropdown genérico usado nos três filtros (null = "Todos").
  Widget _filtro<T>(String rotulo, T? valor, List<T> opcoes, String Function(T) texto,
      void Function(T?) aoMudar) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: DropdownButton<T?>(
        value: valor,
        hint: Text(rotulo),
        items: [
          DropdownMenuItem<T?>(value: null, child: Text('$rotulo: todos')),
          ...opcoes.map((o) => DropdownMenuItem<T?>(value: o, child: Text(texto(o)))),
        ],
        onChanged: (v) => setState(() => aoMudar(v)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = widget.repo;
    return ListenableBuilder(
      listenable: repo,
      builder: (_, __) {
        final itens = repo.consultar(
            busca: _busca, categoria: _categoria, area: _area, autor: _autor);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Unify'),
            actions: [
              Center(child: Text(repo.usuario!)),
              IconButton(icon: const Icon(Icons.logout), tooltip: 'Sair', onPressed: repo.sair),
            ],
          ),
          floatingActionButton:
              FloatingActionButton(onPressed: _novo, child: const Icon(Icons.add)),
          body: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar por palavra-chave',
                    border: OutlineInputBorder()),
                onChanged: (v) => setState(() => _busca = v),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                _filtro<Categoria>('Categoria', _categoria, Categoria.values,
                    (c) => c.rotulo, (v) => _categoria = v),
                _filtro<String>('Área', _area, repo.areas, (a) => a, (v) => _area = v),
                _filtro<String>('Autor', _autor, repo.autores, (a) => a, (v) => _autor = v),
              ]),
            ),
            Expanded(
              child: itens.isEmpty
                  ? const Center(child: Text('Nenhuma informação encontrada.'))
                  : ListView.builder(
                      itemCount: itens.length,
                      itemBuilder: (_, k) {
                        final i = itens[k];
                        return ListTile(
                          title: Text(i.titulo),
                          subtitle: Text('${i.categoria.rotulo} • ${i.area} • ${i.autor}'),
                          onTap: () => _abrir(i),
                        );
                      },
                    ),
            ),
          ]),
        );
      },
    );
  }
}
