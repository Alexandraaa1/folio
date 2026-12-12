import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:folio/main.dart';

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(768, 1024),
    const Size(1440, 900),
  ]) {
    testWidgets('Пустой экран и форма при $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const FolioApp());
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('folio.'), findsOneWidget);
      expect(find.text('Мои проекты'), findsWidgets);
      expect(find.text('У вас пока нет подборок'), findsOneWidget);
      expect(find.text('Создайте первую подборку своих работ'), findsOneWidget);
      await tester.tap(find.text('Создать подборку'));
      await tester.pumpAndSettle();
      expect(find.text('Новая подборка'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '   ');
      await tester.tap(find.text('Создать'));
      await tester.pumpAndSettle();
      expect(find.text('Введите название'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '  Пейзажи  ');
      await tester.enterText(find.byType(TextFormField).last, 'Север');
      await tester.tap(find.text('Создать'));
      await tester.pumpAndSettle();
      expect(find.text('Пейзажи'), findsOneWidget);
      expect(find.text('Север'), findsOneWidget);
      expect(find.text('У вас пока нет подборок'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Отмена сохраняет список, описание необязательно', (
    tester,
  ) async {
    await tester.pumpWidget(const FolioApp());
    for (final action in ['Создать', 'Отмена']) {
      await tester.tap(find.text('Создать подборку'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        action == 'Создать' ? 'Серия' : 'Новая',
      );
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
    }
    expect(find.text('Серия'), findsOneWidget);
    expect(find.text('Новая'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });
  testWidgets('Новая подборка появляется перед предыдущей', (tester) async {
    await tester.pumpWidget(const FolioApp());
    for (final name in ['Зима', 'Весна']) {
      await tester.tap(find.text('Создать подборку'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, name);
      await tester.tap(find.text('Создать'));
      await tester.pumpAndSettle();
    }
    final first = tester.getTopLeft(find.text('Весна'));
    final second = tester.getTopLeft(find.text('Зима'));
    expect(first.dx, lessThan(second.dx));
    expect(first.dy, second.dy);
  });
}
