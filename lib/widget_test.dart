import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unify/dados.dart';
import 'package:unify/main.dart';

void main() {
  testWidgets('entra, cadastra e encontra uma informação', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = Store();
    await tester.runAsync(store.carregar);
    await tester.pumpWidget(UnifyApp(store));

    // Entrada: informa o nome.
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma informação'), findsOneWidget);

    // Cadastro: título, área e conteúdo (a categoria já vem marcada).
    await tester.tap(find.text('Nova'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Passos do deploy');
    await tester.enterText(campos.at(1), 'Backend');
    await tester.enterText(campos.at(2), 'Gerar o APK e instalar.');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Passos do deploy'), findsOneWidget);

    // Busca: um termo que não existe esvazia a lista.
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('Passos do deploy'), findsNothing);
  });
}
