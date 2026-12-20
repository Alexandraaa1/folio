import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:folio/main.dart';
import 'package:folio/repository.dart';

void main() {
  testWidgets('Проверка названия и переход в архив', (tester) async {
    await tester.pumpWidget(FolioApp(Repository(false)));
    await tester.pumpAndSettle();
    expect(find.text('У вас пока нет подборок'), findsOneWidget);
    await tester.tap(find.text('Создать подборку'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '   ');
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();
    expect(find.text('Введите название'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мои работы'));
    await tester.pumpAndSettle();
    expect(find.text('Добавить работы'), findsOneWidget);
  });
}
