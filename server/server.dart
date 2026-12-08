// Duas APIs JSON, cada uma guardada num arquivo: perfis (porta 8081) e informações (porta 8082).
// Rotas das duas:  GET /  lista · POST /  cria ou atualiza (pelo "id") · DELETE /<id>  remove.
// Toda resposta devolve a lista completa. Rodar, na raiz do projeto:  dart server/server.dart
import 'dart:convert';
import 'dart:io';

Future<void> api(int porta, String arquivo) async {
  final f = File(arquivo);
  final itens = f.existsSync() ? jsonDecode(f.readAsStringSync()) as List : [];
  final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, porta);
  print('http://127.0.0.1:$porta  ->  $arquivo');

  await for (final r in servidor) {
    r.response.headers
      ..set('Access-Control-Allow-Origin', '*') // o app web roda em outra porta
      ..set('Access-Control-Allow-Headers', '*')
      ..set('Access-Control-Allow-Methods', 'GET, POST, DELETE, OPTIONS')
      ..contentType = ContentType.json;
    try {
      if (r.method == 'POST') {
        final novo = jsonDecode(await utf8.decoder.bind(r).join());
        final k = itens.indexWhere((e) => e['id'] == novo['id']);
        if (k < 0) {
          itens.insert(0, novo);
        } else {
          itens[k] = novo;
        }
      } else if (r.method == 'DELETE') {
        itens.removeWhere((e) => e['id'] == r.uri.pathSegments.first);
      }
      if (r.method == 'POST' || r.method == 'DELETE') f.writeAsStringSync(jsonEncode(itens));
      r.response.write(jsonEncode(itens));
    } catch (_) {
      r.response.statusCode = 400;
    }
    await r.response.close();
  }
}

void main() {
  api(8081, 'server/perfis.json');
  api(8082, 'server/informacoes.json');
}
