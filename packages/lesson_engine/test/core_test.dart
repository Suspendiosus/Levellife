import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_engine/core.dart';
import 'dart:io';

void main() {
  test('catalog', () {
    validate();
    expect(cards.length, 13);
  });
  test('direct search', () {
    for (final q in [
      'как сварить макароны?',
      'макарошки',
      'где на пачке время',
      'макороны',
    ]) {
      expect(search(q).first.id, 'C06.11');
    }
    expect(search('скока варить рис').first.id, 'C06.12');
    for (final q in [
      'повестка',
      'как получить отпуск',
      'как записаться к врачу',
      'риски кредита',
      'где дюбель',
    ]) {
      expect(search(q), isEmpty);
    }
  });
  test(
    'independent copies, atomic restart, invalid and foreign backups',
    () async {
      final dir = Directory.systemTemp.createTempSync();
      addTearDown(() => dir.deleteSync(recursive: true));
      final db = Store('life', dir);
      final p = db.read();
      p.complete(cards.first.id);
      p.complete(cards.first.id);
      p.copyList(0);
      p.copyList(0);
      p.lists.first['items'][0]['state'] = 2;
      await db.write(p);
      final q = db.read();
      expect(q.xp, 10);
      expect(q.lists.last['items'][0]['state'], 0);
      expect(q.lists.first['items'][0]['state'], 2);
      expect(
        () => Store('muslim', dir).decode(db.encode(p)),
        throwsFormatException,
      );
      expect(
        () => db.decode(db.encode(p).replaceFirst('C', 'Z')),
        throwsFormatException,
      );
    },
  );
}
