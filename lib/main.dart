import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'dados.dart';

// Paleta do projeto (o Celadon Blue 247BA0 e os tons das categorias ficam em dados.dart).
const prussian = Color(0xFF13293D), sapphire = Color(0xFF006494);
const carolina = Color(0xFF1B98E0), azure = Color(0xFFE8F1F2);
const _linha = Color(0xFFC9DCE1), _erro = Color(0xFFB3261E), _ouro = Color(0xFFD4AF37);
final _suave = TextStyle(fontSize: 12.5, color: prussian.withValues(alpha: .65));

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store();
  try {
    await store.carregar();
  } catch (_) {
    return runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Text('Servidor fora do ar.\nInicie com: dart server/server.dart',
                    textAlign: TextAlign.center)))));
  }
  runApp(UnifyApp(store));
}

class UnifyApp extends StatelessWidget {
  final Store store;
  const UnifyApp(this.store, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Unify',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: const ColorScheme.light(
              primary: sapphire, onPrimary: Colors.white, secondary: carolina,
              surface: Colors.white, onSurface: prussian),
          scaffoldBackgroundColor: azure,
        ),
        // Sem usuário abre a entrada; com usuário abre a lista.
        home: ListenableBuilder(
          listenable: store,
          builder: (_, __) => store.usuario == null ? Entrada(store) : Home(store),
        ),
      );
}

/// Entrada: o nome digitado identifica o autor das informações.
class Entrada extends StatefulWidget {
  final Store store;
  const Entrada(this.store, {super.key});
  @override
  State<Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<Entrada> {
  final nome = TextEditingController();
  String area = areas.first;

  void _entrar() {
    if (nome.text.trim().isNotEmpty) widget.store.entrar(nome.text.trim(), area);
  }

  @override
  void dispose() {
    nome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: prussian,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _marca(52, Colors.white),
                  const SizedBox(height: 8),
                  const Text('Informação da equipe, num só lugar.',
                      style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 40),
                  TextField(controller: nome, onSubmitted: (_) => _entrar(), decoration: _deco(rotulo: 'Seu nome')),
                  const SizedBox(height: 20),
                  const Text('Sua área', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final a in areas)
                      ChoiceChip(
                        label: Text(a),
                        selected: area == a,
                        showCheckmark: false,
                        selectedColor: carolina,
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                        labelStyle: const TextStyle(color: prussian, fontWeight: FontWeight.w600),
                        onSelected: (_) => setState(() => area = a),
                      ),
                  ]),
                  const SizedBox(height: 24),
                  FilledButton(style: _botao(carolina, prussian), onPressed: _entrar, child: const Text('Entrar')),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Lista com busca e filtros (histórias 4, 5 e 6); toque abre os detalhes.
class Home extends StatefulWidget {
  final Store store;
  const Home(this.store, {super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Store get store => widget.store;
  String busca = '';
  String? categoria, area, autor; // filtros ativos (nulo = todos)

  /// Abre o formulário: nova informação ou edição de [info].
  void _form([Informacao? info]) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => FormTela(store, info)));

  /// Pede confirmação e remove a informação.
  Future<void> _excluir(Informacao i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Excluir informação?'),
        content: Text('“${i.titulo}” será removida.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancelar')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _erro),
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (ok == true) await store.remover(i);
  }

  /// Detalhes completos; editar e excluir só aparecem para o autor (história 7).
  void _detalhe(Informacao i) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: Colors.white,
        builder: (sheet) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _tag(i.categoria),
            const SizedBox(height: 12),
            Text(i.titulo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: prussian)),
            const SizedBox(height: 8),
            Text('${i.area} · por ${_autor(i)}\nCriada em ${_d(i.criadoEm)}\n'
                '${i.editadoEm == null ? 'Nunca editada' : 'Última edição em ${_d(i.editadoEm!)}'}',
                style: _suave.copyWith(height: 1.5)),
            const Divider(height: 28, color: _linha),
            SelectableText(i.conteudo, style: const TextStyle(fontSize: 15, height: 1.5)),
            if (store.ehAutor(i)) ...[
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: _erro, side: const BorderSide(color: _erro),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () {
                      Navigator.pop(sheet);
                      _excluir(i);
                    },
                    child: const Text('Excluir'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: _botao(),
                    onPressed: () {
                      Navigator.pop(sheet);
                      _form(i);
                    },
                    child: const Text('Editar'),
                  ),
                ),
              ]),
            ],
          ]),
        ),
      );

  /// Botão-menu de filtro. "Todos" usa valor vazio, porque nulo cancelaria o menu.
  Widget _filtro(String rotulo, String? atual, List<String> opcoes, void Function(String?) definir) =>
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: PopupMenuButton<String>(
          tooltip: rotulo,
          enabled: opcoes.isNotEmpty,
          onSelected: (v) => setState(() => definir(v.isEmpty ? null : v)),
          itemBuilder: (_) => [
            const PopupMenuItem(value: '', child: Text('Todos')),
            for (final o in opcoes) PopupMenuItem(value: o, child: Text(o)),
          ],
          child: Chip(
            label: Text(atual == null ? rotulo : '$rotulo: $atual'),
            labelStyle: TextStyle(fontWeight: FontWeight.w600, color: atual == null ? prussian : Colors.white),
            backgroundColor: atual == null ? Colors.white : prussian,
            side: BorderSide(color: atual == null ? _linha : prussian),
            shape: const StadiumBorder(),
          ),
        ),
      );

  String _autor(Informacao i) => store.ehPO(i) ? '${i.autor} (P.O)' : i.autor;

  /// Cartão da lista: título, prévia, categoria, área e autor (história 4). Do P.O: contorno dourado.
  Widget _cartao(Informacao i) => Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: store.ehPO(i) ? const BorderSide(color: _ouro, width: 2.5) : const BorderSide(color: _linha)),
        child: InkWell(
          onTap: () => _detalhe(i),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(i.titulo, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: prussian)),
              const SizedBox(height: 4),
              Text(i.conteudo, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: prussian.withValues(alpha: .8), height: 1.35)),
              const SizedBox(height: 12),
              Row(children: [
                _tag(i.categoria),
                const SizedBox(width: 10),
                Expanded(child: Text('${i.area} · ${_autor(i)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: _suave)),
                Text(_d(i.editadoEm ?? i.criadoEm), style: _suave),
              ]),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final t = busca.toLowerCase();
          final filtrada = store.itens.where((i) =>
              (categoria == null || i.categoria.nome == categoria) &&
              (area == null || i.area == area) &&
              (autor == null || i.autor == autor) &&
              '${i.titulo} ${i.conteudo}'.toLowerCase().contains(t));
          // P.O primeiro (a ordem de cada grupo é mantida)
          final lista = [...filtrada.where(store.ehPO), ...filtrada.where((i) => !store.ehPO(i))];
          final nome = store.usuario ?? '?';

          return Scaffold(
            appBar: AppBar(
              backgroundColor: azure,
              surfaceTintColor: Colors.transparent,
              centerTitle: false,
              title: _marca(26, prussian),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: PopupMenuButton<String>(
                    tooltip: 'Conta',
                    onSelected: (_) => store.sair(),
                    itemBuilder: (_) => [PopupMenuItem(value: 'sair', child: Text('Sair ($nome)'))],
                    child: CircleAvatar(
                        radius: 18,
                        backgroundColor: prussian,
                        child: Text(nome[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
                onPressed: _form,
                backgroundColor: sapphire,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add),
                label: const Text('Nova')),
            body: _centro(Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                    onChanged: (v) => setState(() => busca = v),
                    decoration: _deco(dica: 'Buscar por título ou conteúdo', icone: const Icon(Icons.search))),
              ),
              SizedBox(
                height: 40,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  _filtro('Categoria', categoria, [for (final c in Categoria.values) c.nome], (v) => categoria = v),
                  _filtro('Área', area, {for (final i in store.itens) i.area}.toList()..sort(), (v) => area = v),
                  _filtro('Autor', autor, {for (final i in store.itens) i.autor}.toList()..sort(), (v) => autor = v),
                ]),
              ),
              Expanded(
                child: lista.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                              store.itens.isEmpty
                                  ? 'Nenhuma informação por aqui ainda.\nToque em “Nova” para registrar a primeira.'
                                  : 'Nada encontrado com essa busca ou esses filtros.',
                              textAlign: TextAlign.center,
                              style: _suave.copyWith(fontSize: 14, height: 1.4)),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                        itemCount: lista.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, k) => _cartao(lista[k]),
                      ),
              ),
            ])),
          );
        },
      );
}

/// Formulário para criar ou editar (histórias 1, 2, 3 e 7).
class FormTela extends StatefulWidget {
  final Store store;
  final Informacao? info; // nulo = nova informação
  const FormTela(this.store, this.info, {super.key});
  @override
  State<FormTela> createState() => _FormTelaState();
}

class _FormTelaState extends State<FormTela> {
  final _chave = GlobalKey<FormState>();
  late final titulo = TextEditingController(text: widget.info?.titulo),
      area = TextEditingController(text: widget.info?.area),
      conteudo = TextEditingController(text: widget.info?.conteudo);
  late Categoria categoria = widget.info?.categoria ?? Categoria.processo;

  /// Valida os obrigatórios e salva; o autor é o usuário atual.
  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    final i = widget.info ?? Informacao(id: '${DateTime.now().microsecondsSinceEpoch}', autor: widget.store.usuario!);
    i
      ..titulo = titulo.text.trim()
      ..area = area.text.trim()
      ..conteudo = conteudo.text.trim()
      ..categoria = categoria;
    await widget.store.salvar(i, nova: widget.info == null);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    titulo.dispose();
    area.dispose();
    conteudo.dispose();
    super.dispose();
  }

  String? _obrig(String? v) => (v ?? '').trim().isEmpty ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: azure,
          surfaceTintColor: Colors.transparent,
          title: Text(widget.info == null ? 'Nova informação' : 'Editar informação',
              style: const TextStyle(fontWeight: FontWeight.w700, color: prussian)),
        ),
        body: _centro(Form(
          key: _chave,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            TextFormField(controller: titulo, decoration: _deco(rotulo: 'Título'), validator: _obrig),
            const SizedBox(height: 20),
            const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('Categoria', style: TextStyle(fontWeight: FontWeight.w600, color: prussian))),
            SegmentedButton<Categoria>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                  backgroundColor: Colors.white, foregroundColor: prussian,
                  selectedBackgroundColor: prussian, selectedForegroundColor: Colors.white,
                  side: const BorderSide(color: _linha)),
              segments: [for (final c in Categoria.values) ButtonSegment(value: c, label: Text(c.nome))],
              selected: {categoria},
              onSelectionChanged: (s) => setState(() => categoria = s.first),
            ),
            const SizedBox(height: 20),
            TextFormField(controller: area, decoration: _deco(rotulo: 'Área', dica: 'Ex.: Backend, QA, Design'), validator: _obrig),
            const SizedBox(height: 20),
            TextFormField(controller: conteudo, minLines: 6, maxLines: 12, decoration: _deco(rotulo: 'Conteúdo'), validator: _obrig),
            const SizedBox(height: 28),
            FilledButton(style: _botao(), onPressed: _salvar, child: const Text('Salvar')),
          ]),
        )),
      );
}

// ---------- Peças compartilhadas ----------

/// "Unify." com o ponto em Carolina Blue.
Widget _marca(double tamanho, Color cor) => Text.rich(
      const TextSpan(text: 'Unify', children: [TextSpan(text: '.', style: TextStyle(color: carolina))]),
      style: TextStyle(fontSize: tamanho, fontWeight: FontWeight.w800, letterSpacing: -1, color: cor),
    );

/// Selo da categoria: bolinha colorida num fundo suave.
Widget _tag(Categoria c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.cor.withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c.cor, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(c.nome, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: prussian)),
      ]),
    );

/// Limita a largura do conteúdo (fica bom também no computador e na web).
Widget _centro(Widget filho) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: filho));

OutlineInputBorder _contorno(Color cor, [double largura = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: cor, width: largura));

/// Campo branco com borda fina; o foco usa Carolina Blue.
InputDecoration _deco({String? rotulo, String? dica, Widget? icone}) => InputDecoration(
    labelText: rotulo, hintText: dica, prefixIcon: icone, filled: true, fillColor: Colors.white,
    border: _contorno(_linha), focusedBorder: _contorno(carolina, 2),
    errorBorder: _contorno(_erro), focusedErrorBorder: _contorno(_erro, 2));

/// Botão cheio de 52 de altura (cores opcionais).
ButtonStyle _botao([Color? fundo, Color? texto]) => FilledButton.styleFrom(
    backgroundColor: fundo, foregroundColor: texto, minimumSize: const Size.fromHeight(52),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)));

/// dd/mm/aaaa
String _d(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
