// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:unify/dados.dart';

void main() {
  test('Informacao vai e volta do JSON (formato guardado pela API)', () {
    final i = Informacao(
        id: '1', autor: 'Ana', titulo: 'Deploy', conteudo: 'Passos', area: 'QA', categoria: Categoria.teste);
    final volta = Informacao.fromJson(jsonDecode(jsonEncode(i)));
    expect(volta.titulo, 'Deploy');
    expect(volta.categoria, Categoria.teste);
    expect(volta.editadoEm, isNull);
  });
}