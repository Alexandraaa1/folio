import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/repository.dart';

void main() {
  test('Публикация, обновление и закрытие доступа', () async {
    final repo = Repository(false);
    repo.works['a'] = Uint8List.fromList([1]);
    repo.works['b'] = Uint8List.fromList([2]);
    await repo.profile('Саша', 'mail@example.org', 'Иллюстратор');
    await repo.save(const Project(id:'p', title:'Песенник', ids:['a'], published:true));
    final album = (await repo.open('p'))!;
    expect(album.pictures.single.first, 1);
    expect(album.author, 'Саша');
    expect(album.about, 'Иллюстратор');
    await repo.save(const Project(id:'p', title:'Издание 2', ids:['b'], published:true));
    expect((await repo.open('p'))!.pictures.single.first, 2);
    await repo.save(const Project(id:'p', title:'Издание 2', ids:['b']));
    expect(await repo.open('p'), isNull);
    expect(repo.works.length, 2);
  });
  test('Нельзя сохранить пустую подборку', () async {
    await expectLater(Repository(false).save(const Project(title:'Новая')),throwsFormatException);
  });
}
