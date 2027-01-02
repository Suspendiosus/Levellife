import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_engine/core.dart';

import 'dart:io';

void main() {
  test('every planned topic has a real lesson', () {
    const expectedCounts = [
      29,
      45,
      20,
      16,
      20,
      50,
      6,
      6,
      6,
      6,
      6,
      6,
      6,
      6,
      16,
      6,
      12,
    ];
    final expected = {
      for (int c = 0; c < expectedCounts.length; c++)
        for (int n = 1; n <= expectedCounts[c]; n++)
          'C${(c + 1).toString().padLeft(2, '0')}.${n.toString().padLeft(2, '0')}',
    };
    expect(expected.length, 262);
    final actual = cards.map((c) => c.id.substring(0, 6)).toSet();
    expect(expected.difference(actual), isEmpty);
    for (final id in [
      'C06.51',
      'C06.52',
      'C06.53',
      'C06.54',
      'C06.55',
      'C06.56',
      'C14.07',
      'C14.08',
    ]) {
      expect(actual, contains(id));
    }
  });
  test('outdoor cooking and alcohol queries are specific', () {
    for (final e in {
      'как разжечь костер': 'C06.52',
      'как разжечь мангал': 'C06.53',
      'угли из дров': 'C06.54',
      'как мариновать шашлык': 'C06.55',
      'как жарить шашлык': 'C06.56',
      'как потушить костер': 'C06.57',
      'мешать алкоголь': 'C14.07',
      'алкогольное отравление': 'C14.08',
    }.entries) {
      expect(search(e.key).first.id, e.value, reason: e.key);
    }
  });
  test(
    'emergency search shows specific safe next steps without hiding SOS',
    () {
      expect(urgent('горит масло'), isTrue);
      expect(emergencyGuides('горит масло').first.id, 'C06.05');
      expect(urgent('пахнет газом'), isTrue);
      expect(emergencyGuides('пахнет газом').first.id, 'C14.05');
      expect(urgent('человек не дышит'), isTrue);
      expect(emergencyGuides('человек не дышит').first.id, 'C14.01');
      expect(urgent('как пожарить шашлык'), isFalse);
      expect(urgent('алгоритм работы'), isFalse);
    },
  );
  test('every title finds its own card or the emergency guidance', () {
    final missing = <String>[];
    for (final c in cards) {
      final results = urgent(c.title)
          ? emergencyGuides(c.title)
          : search(c.title);
      if (!results.any((r) => r.id == c.id)) missing.add(c.id);
    }
    expect(missing, isEmpty);
  });
  test('first dormitory journey is discoverable and has checklists', () {
    final route = cards.where((c) => c.stage == 'Первое общежитие').toList();
    expect(route.length, 18);
    expect(route.first.id, 'C05.21');
    expect(route.last.id, 'C05.38');
    expect(search('общага').map((c) => c.id), route.map((c) => c.id));
    expect(search('что взять в общагу').first.id, 'C05.24');
    expect(search('шумные соседи в общежитии').first.id, 'C05.31');
    expect(route.every((c) => c.items.length >= 2), isTrue);
    expect(cards[303].id, 'C16.09');
    expect(search('первое общежитие').map((c) => c.id), route.map((c) => c.id));
  });
  test(
    'bereavement guidance is an ordered route and urgent cases retain SOS',
    () {
      final route = cards.where((c) => c.stage == 'Утрата близкого').toList();
      expect(route.length, 9);
      expect(route.every(guidanceOnly), isTrue);
      expect(learningRecommendations(3).any(guidanceOnly), isFalse);
      expect(
        search('как организовать похороны').map((c) => c.id),
        route.map((c) => c.id),
      );
      expect(search('умер человек дома').first.id, 'C11.09');
      expect(search('пособие на погребение').first.id, 'C11.15');
      expect(urgent('человек не дышит'), isTrue);
    },
  );
  test('catalog', () {
    validate();
    expect(cards.length, 379);
    expect(cards.map((c) => c.stage).toSet().length, 21);
    expect(cards.map((c) => c.id.substring(0, 3)).toSet().length, 17);
  });
  test('full first flight journey is searchable and keeps the old id', () {
    expect(cards[10].id, 'C13.06');
    const topics = {
      'международный рейс': 'C13.07',
      'как купить авиабилет': 'C13.08',
      'что брать в ручную кладь': 'C13.09',
      'как зарегистрироваться на рейс': 'C13.10',
      'как пройти паспортный контроль': 'C13.11',
      'как найти выход на посадку': 'C13.12',
      'как пересесть на другой самолёт': 'C13.13',
      'как получить багаж': 'C13.14',
    };
    for (final e in topics.entries) {
      expect(search(e.key).first.id, e.value, reason: e.key);
    }
    expect(cards.where((c) => c.stage == 'Первый перелёт'), hasLength(9));
    expect(search('первый полёт').map((c) => c.id), [
      'C13.07',
      'C13.08',
      'C13.09',
      'C13.06',
      'C13.10',
      'C13.11',
      'C13.12',
      'C13.13',
      'C13.14',
    ]);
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
    for (final q in ['риски кредита']) {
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
      'как перекрыть воду': 'C03.01',
      'что такое сифон': 'C03.05',
      'как выбрать лампочку': 'C04.08',
      'почему индикаторная отвёртка не светится': 'C04.12',
      'за что я плачу в жкх': 'C05.07',
      'как написать заявление на отпуск': 'C10.03',
      'как найти налоговое уведомление': 'C08.05',
      'как написать претензию в магазин': 'C17.08',
      'первый визит к урологу': 'C14.02.urology',
      'первый визит к гинекологу': 'C14.02.gynecology',
      'как подготовиться к визиту в военкомат': 'C11.06.military',
      'что делать с повесткой': 'C11.06.military',
      'как пожарить яичницу': 'C06.09',
      'как варить суп': 'C06.14',
      'как замесить тесто': 'C06.29',
      'как сварить кофе в турке': 'C06.43',
      'как пользоваться стиралкой': 'C01.08',
    };
    for (final entry in examples.entries) {
      final result = search(entry.key);
      expect(result, isNotEmpty, reason: entry.key);
      expect(result.first.id, entry.value, reason: entry.key);
    }
    expect(search('совершенно неизвестная тема 123'), isEmpty);
    expect(search('риски кредита'), isEmpty);
    expect(search('горит масло'), isEmpty);
    expect(urgent('пожар в квартире'), isTrue);
    expect(urgent('как пожарить яичницу'), isFalse);
  });
  test('recommendations respect interest without restricting search', () {
    final common = recommendations(0);
    expect(common.every((c) => c.audience == 0), isTrue);
    expect(recommendations(1).any((c) => c.id == 'C14.02.urology'), isTrue);
    expect(recommendations(1).any((c) => c.id == 'C14.02.gynecology'), isFalse);
    expect(recommendations(2).any((c) => c.id == 'C14.02.gynecology'), isTrue);
    expect(recommendations(2).any((c) => c.id == 'C14.02.urology'), isFalse);
    expect(recommendations(3), hasLength(cards.length));
    expect(search('гинеколог').first.id, 'C14.02.gynecology');
    expect(search('уролог').first.id, 'C14.02.urology');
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
