/// Tipos de informação que a equipe pode registrar (vem da Parte 1 do projeto).
enum Categoria {
  mudanca('Histórico de mudanças'),
  processo('Info-chave de processo'),
  teste('Relatório de teste'),
  outro('Outro');

  final String rotulo;
  const Categoria(this.rotulo);
}

/// Registro de uma edição: quem editou e quando (história "histórico de mudanças").
class Edicao {
  final String autor;
  final DateTime data;
  Edicao(this.autor, this.data);

  Map<String, dynamic> toJson() => {'autor': autor, 'data': data.toIso8601String()};
  factory Edicao.fromJson(Map<String, dynamic> j) =>
      Edicao(j['autor'], DateTime.parse(j['data']));
}

/// Uma informação compartilhada pela equipe.
class Informacao {
  final String id;
  String titulo;
  String conteudo;
  Categoria categoria;
  String area; // ex: Backend, QA, Design
  final String autor; // quem criou (só ele edita/remove)
  final DateTime criadoEm;
  final List<Edicao> edicoes;

  Informacao({
    required this.id,
    required this.titulo,
    required this.conteudo,
    required this.categoria,
    required this.area,
    required this.autor,
    DateTime? criadoEm,
    List<Edicao>? edicoes,
  })  : criadoEm = criadoEm ?? DateTime.now(),
        edicoes = edicoes ?? [];

  /// Data da última edição (ou da criação, se nunca foi editada).
  DateTime get atualizadoEm => edicoes.isEmpty ? criadoEm : edicoes.last.data;

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'conteudo': conteudo,
        'categoria': categoria.name,
        'area': area,
        'autor': autor,
        'criadoEm': criadoEm.toIso8601String(),
        'edicoes': edicoes.map((e) => e.toJson()).toList(),
      };

  factory Informacao.fromJson(Map<String, dynamic> j) => Informacao(
        id: j['id'],
        titulo: j['titulo'],
        conteudo: j['conteudo'],
        categoria: Categoria.values.byName(j['categoria']),
        area: j['area'],
        autor: j['autor'],
        criadoEm: DateTime.parse(j['criadoEm']),
        edicoes: (j['edicoes'] as List).map((e) => Edicao.fromJson(e)).toList(),
      );
}
