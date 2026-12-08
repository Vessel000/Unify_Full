import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/informacao.dart';

/// Guarda os dados e as regras do app. As telas escutam este objeto
/// (ChangeNotifier) e se redesenham sozinhas quando algo muda.
class Repositorio extends ChangeNotifier {
  late final SharedPreferences _prefs;
  final List<Informacao> _itens = [];
  String? usuario; // nome de quem está usando o app

  List<Informacao> get todos => List.unmodifiable(_itens);

  /// Áreas já usadas, para sugerir no filtro e no formulário.
  List<String> get areas => (_itens.map((i) => i.area).toSet().toList()..sort());

  /// Abre o armazenamento local e carrega usuário e informações salvas.
  Future<void> carregar() async {
    _prefs = await SharedPreferences.getInstance();
    usuario = _prefs.getString('usuario');
    final bruto = _prefs.getString('itens');
    if (bruto != null) {
      _itens.addAll((jsonDecode(bruto) as List).map((e) => Informacao.fromJson(e)));
    }
  }

  /// Define quem está usando o app (identifica o autor das informações).
  Future<void> entrar(String nome) async {
    usuario = nome.trim();
    await _prefs.setString('usuario', usuario!);
    notifyListeners();
  }

  /// Sai da conta local (volta para a tela de entrada).
  Future<void> sair() async {
    usuario = null;
    await _prefs.remove('usuario');
    notifyListeners();
  }

  /// Cadastra uma nova informação, com o usuário atual como autor.
  Future<void> adicionar({
    required String titulo,
    required String conteudo,
    required Categoria categoria,
    required String area,
  }) async {
    _itens.insert(
      0,
      Informacao(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: titulo,
        conteudo: conteudo,
        categoria: categoria,
        area: area,
        autor: usuario!,
      ),
    );
    await _salvar();
  }

  /// Edita uma informação e registra quem editou e quando.
  Future<void> editar(
    Informacao info, {
    required String titulo,
    required String conteudo,
    required Categoria categoria,
    required String area,
  }) async {
    info
      ..titulo = titulo
      ..conteudo = conteudo
      ..categoria = categoria
      ..area = area
      ..edicoes.add(Edicao(usuario!, DateTime.now()));
    await _salvar();
  }

  /// Remove uma informação.
  Future<void> remover(Informacao info) async {
    _itens.remove(info);
    await _salvar();
  }

  /// Só o autor pode editar ou remover.
  bool podeEditar(Informacao info) => info.autor == usuario;

  /// Busca por palavra-chave (título/conteúdo) combinada com filtros opcionais.
  List<Informacao> consultar({String busca = '', Categoria? categoria, String? area, String? autor}) {
    final t = busca.toLowerCase();
    return _itens
        .where((i) =>
            (categoria == null || i.categoria == categoria) &&
            (area == null || i.area == area) &&
            (autor == null || i.autor == autor) &&
            (t.isEmpty || i.titulo.toLowerCase().contains(t) || i.conteudo.toLowerCase().contains(t)))
        .toList();
  }

  /// Autores que já cadastraram algo (para o filtro por autor).
  List<String> get autores => (_itens.map((i) => i.autor).toSet().toList()..sort());

  Future<void> _salvar() async {
    await _prefs.setString('itens', jsonEncode(_itens.map((e) => e.toJson()).toList()));
    notifyListeners();
  }
}
