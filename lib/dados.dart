import 'dart:convert';
import 'dart:ui' show Color;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Áreas escolhidas na entrada. As informações do P.O têm prioridade.
const areas = ['Desenvolvedor', 'Scrum Master', 'Tester', 'P.O (Product Owner)'];
const po = 'P.O (Product Owner)';

/// Tipos de informação (história 2); a [cor] identifica a categoria na lista.
enum Categoria {
  mudanca('Mudança', Color(0xFF247BA0)),
  processo('Processo', Color(0xFF006494)),
  teste('Teste', Color(0xFF1B98E0));

  final String nome;
  final Color cor;
  const Categoria(this.nome, this.cor);
}

/// Uma informação da equipe. O [autor] nunca muda; [editadoEm] é nulo até a 1ª edição (história 8).
class Informacao {
  final String id, autor;
  final DateTime criadoEm;
  String titulo, conteudo, area;
  Categoria categoria;
  DateTime? editadoEm;

  Informacao({required this.id, required this.autor, this.titulo = '', this.conteudo = '',
      this.area = '', this.categoria = Categoria.processo, DateTime? criadoEm, this.editadoEm})
      : criadoEm = criadoEm ?? DateTime.now();

  factory Informacao.fromJson(Map<String, dynamic> j) => Informacao(
      id: j['id'], autor: j['autor'], titulo: j['titulo'], conteudo: j['conteudo'], area: j['area'],
      categoria: Categoria.values.byName(j['categoria']), criadoEm: DateTime.parse(j['criadoEm']),
      editadoEm: DateTime.tryParse(j['editadoEm'] ?? ''));

  Map<String, dynamic> toJson() => {
        'id': id, 'autor': autor, 'titulo': titulo, 'conteudo': conteudo, 'area': area,
        'categoria': categoria.name, 'criadoEm': criadoEm.toIso8601String(),
        'editadoEm': editadoEm?.toIso8601String(),
      };
}

/// Chama uma das APIs (8081 = perfis, 8082 = informações) e devolve a lista completa que ela guarda.
Future<List> _api(int porta, String metodo, [Object? corpo, String id = '']) async {
  final r = http.Request(metodo, Uri.parse('http://127.0.0.1:$porta/${Uri.encodeComponent(id)}'));
  if (corpo != null) {
    r.headers['Content-Type'] = 'application/json';
    r.body = jsonEncode(corpo);
  }
  final resposta = await http.Response.fromStream(await r.send());
  return jsonDecode(utf8.decode(resposta.bodyBytes)) as List;
}

/// Fala com as APIs e lembra, neste navegador, quem está usando o app.
class Store extends ChangeNotifier {
  late final SharedPreferences _p;
  List<Informacao> itens = [];
  Map<String, String> perfis = {}; // nome -> área
  String? usuario;

  /// Lê o usuário lembrado e busca perfis e informações nas APIs (antes de abrir o app).
  Future<void> carregar() async {
    _p = await SharedPreferences.getInstance();
    usuario = _p.getString('usuario');
    _perfis(await _api(8081, 'GET'));
    _itens(await _api(8082, 'GET'));
  }

  void _perfis(List l) => perfis = {for (final p in l) p['id'] as String: p['area'] as String};

  void _itens(List l) {
    itens = [for (final e in l) Informacao.fromJson(e)];
    notifyListeners();
  }

  /// Entra com [nome] e [area]: grava (ou atualiza) o perfil na API de perfis.
  Future<void> entrar(String nome, String area) async {
    _perfis(await _api(8081, 'POST', {'id': nome, 'area': area}));
    usuario = nome;
    await _p.setString('usuario', nome);
    notifyListeners();
  }

  Future<void> sair() async {
    usuario = null;
    await _p.remove('usuario');
    notifyListeners();
  }

  /// Só o autor pode editar ou remover (história 7).
  bool ehAutor(Informacao i) => i.autor == usuario;

  /// A informação tem prioridade quando o autor é P.O.
  bool ehPO(Informacao i) => perfis[i.autor] == po;

  /// Cria a informação ou grava a edição (a API atualiza pelo id), registrando a data da edição.
  Future<void> salvar(Informacao i, {required bool nova}) async {
    if (!nova) i.editadoEm = DateTime.now();
    _itens(await _api(8082, 'POST', i));
  }

  Future<void> remover(Informacao i) async => _itens(await _api(8082, 'DELETE', null, i.id));
}
