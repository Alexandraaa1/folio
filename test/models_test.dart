import 'package:flutter_test/flutter_test.dart';
import 'package:folio/models/portfolio_collection.dart';

void main() {
  test('Без описания подборка получает пустую строку', () {
    const project = PortfolioCollection(title: 'Акварели');
    expect(project.description, '');
  });

  test('Подборка хранит название и описание отдельно', () {
    const project = PortfolioCollection(title: 'Акварели', description: 'Море');
    expect(project.title, 'Акварели');
    expect(project.description, 'Море');
  });
}
