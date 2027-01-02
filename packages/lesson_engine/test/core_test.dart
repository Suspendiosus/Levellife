import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_engine/core.dart';

import 'dart:io';

void main() {
  test('catalog', () {
    validate();
    expect(cards.length, 49);
    expect(cards.map((c) => c.stage).toSet().length, 12);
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
    for (final q in ['повестка', 'как получить отпуск', 'риски кредита']) {
      expect(search(q), isEmpty);
    }
  });
  test('new household queries find the most specific card first', () {
    const examples = {
      'как читать бирку одежды': 'C01.02',
      'как заштопать носок': 'C01.14',
      'как мыть посуду руками': 'C01.17',
      'какая отвёртка под крест': 'C02.07',
      'в чем разница между дрелью и перфоратором': 'C02.18',
      'что такое SDS': 'C02.24',
      'какой дюбель для гипсокартона': 'C02.42',
      'какой дюбель для газоблока': 'C02.41',
      'как читать размер M6×30': 'C02.34',
      'как сравнить цену за килограмм': 'C07.04',
      'как заварить чай': 'C06.42',
      'как настроить вайфай': 'C15.11',
      'как записаться к врачу': 'C14.02.booking',
    };
    for (final entry in examples.entries) {
      final result = search(entry.key);
      expect(result, isNotEmpty, reason: entry.key);
      expect(result.first.id, entry.value, reason: entry.key);
    }
    expect(search('совершенно неизвестная тема 123'), isEmpty);
    expect(search('риски кредита'), isEmpty);
    expect(search('горит масло'), isEmpty);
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
      for (var i = 0; i < cards.length; i++) {
        p.copyList(i);
      }
      p.copyList(0);
      p.lists.first['items'][0]['state'] = 2;
      await db.write(p);
      final q = db.read();
      expect(q.xp, 10);
      expect(q.lists.length, cards.length + 1);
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
