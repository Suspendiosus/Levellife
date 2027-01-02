import 'dart:io';
import 'dart:convert';

import 'package:crypto/crypto.dart';
part 'catalog.dart';
part 'expanded_catalog.dart';
part 'everyday_catalog.dart';
part 'flight_catalog.dart';
part 'full_curriculum.dart';

typedef JsonRow = Map<String, dynamic>;

class Profile {
  final JsonRow data;
  Profile(this.data);
  factory Profile.fresh() => Profile({
    'schema': 2,
    'done': [],
    'known': [],
    'star': [],
    'recent': [],
    'retry': [],
    'missions': [],
    'lists': [],
    'theme': 0,
    'focus': 0,
    'welcome': true,
    'group': 0,
    'position': {},
  });
  List get lists => data['lists'];
  int get xp => 10 * (data['done'] as List).length;
  void flag(String key, String id, bool value) {
    final l = data[key] as List;
    l.remove(id);
    if (value) l.add(id);
  }

  void complete(String id) {
    flag('done', id, true);
    flag('retry', id, false);
  }

  String uid() => DateTime.now().microsecondsSinceEpoch.toString();
  JsonRow item(String title, [String? origin]) => {
    'id': uid(),
    'source': origin,
    'title': title,
    'state': 0,
  };
  void copyList(int index, {String? title}) {
    final c = index < 0 ? null : cards[index];
    final id = uid();
    lists.add({
      'id': id,
      'title': title ?? c!.stage,
      'guide': c?.id,
      'template': c == null ? null : 'T-${c.id}',
      'version': 1,
      'items': [
        if (c != null)
          for (int i = 0; i < c.items.length; i++)
            {...item(c.items[i], '${c.id}-$i'), 'id': '$id-$i'},
      ],
    });
  }
}

void check(bool ok) {
  if (!ok) throw const FormatException('Неверный формат');
}

class Store {
  final String edition;
  final Directory dir;
  Store(this.edition, this.dir);
  File get file => File('${dir.path}/$edition.json');
  String encode(Profile p) {
    final body = jsonEncode({'edition': edition, 'data': p.data});
    return jsonEncode({
      'body': body,
      'sha256': sha256.convert(utf8.encode(body)).toString(),
    });
  }

  Profile decode(String input) {
    try {
      check(input.length <= 2000000);
      final outer = jsonDecode(input);
      final body = outer['body'] as String;
      check(outer['sha256'] == sha256.convert(utf8.encode(body)).toString());
      final doc = jsonDecode(body);
      check(doc['edition'] == edition);
      final d = doc['data'] as JsonRow;
      if (d['schema'] == 1) {
        d.putIfAbsent('position', () => {});
        d['schema'] = 2;
      }
      check(d['schema'] == 2 && d['welcome'] is bool);
      bool range(dynamic v, int max) => v is int && v >= 0 && v < max;
      check(
        range(d['theme'], 3) &&
            range(d['focus'], cards.length) &&
            range(d['group'], 4),
      );
      final ids = cards.map((c) => c.id).toSet();
      for (final key in [
        'done',
        'known',
        'recent',
        'star',
        'retry',
        'missions',
      ]) {
        final list = d[key] as List;
        check(list.toSet().length == list.length && list.every(ids.contains));
      }
      (d['position'] as JsonRow).forEach(
        (id, v) => check(ids.contains(id) && range(v, 3)),
      );
      bool title(dynamic s) =>
          s is String && s.trim().isNotEmpty && s.length <= 240;
      final seen = <String>{};
      for (final l in d['lists'] as List) {
        check(title(l['title']) && seen.add(l['id']) && l['version'] == 1);
        final g = l['guide'];
        check(
          g == null
              ? l['template'] == null
              : ids.contains(g) && l['template'] == 'T-$g',
        );
        final keys = <String>{};
        for (final i in l['items'] as List) {
          check(
            keys.add(i['id']) &&
                title(i['title']) &&
                range(i['state'], 3) &&
                (i['source'] == null || i['source'] is String),
          );
        }
      }
      return Profile(d);
    } catch (_) {
      throw const FormatException('Копия повреждена или от другого издания');
    }
  }

  Profile read() =>
      file.existsSync() ? decode(file.readAsStringSync()) : Profile.fresh();
  Future<void> _tail = Future.value();
  Future<void> write(Profile p) {
    final snapshot = encode(p);
    final next = _tail.then((_) async {
      decode(snapshot);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(snapshot, flush: true);
      await tmp.rename(file.path);
    });
    _tail = next.catchError((Object _) {});
    return next;
  }
}

String clean(String q) => q
    .toLowerCase()
    .replaceAll('ё', 'е')
    .replaceAll(RegExp('[^а-яa-z0-9]+'), ' ')
    .trim();
bool urgent(String q) {
  final v = clean(q);
  if (RegExp(r'(?:^| )пожар(?:а|у|е|ом|ы|ов)?(?: |$)').hasMatch(v)) {
    return true;
  }
  final risk = v.replaceAll('не горит', '');
  return RegExp(
    r'(?:^| )горит(?: |$)|загорел|запах газа|пахнет газ|угрожа|травм|задым|залива|затоп|(?:^| )112(?: |$)|напали|утечка газа|не дышит|без сознания|не просыпается|сильное кровотечение|вспыхнуло масло',
  ).hasMatch(risk);
}

/// Urgency is never downgraded to a lesson or quiz. The SOS screen precedes
/// a short list of relevant safe guidance, not a diagnostic decision.
List<Skill> emergencyGuides(String input) {
  final q = clean(input);
  final ids = <String>[];
  if (q.contains('масло') || q.contains('сковород')) ids.add('C06.05');
  if (q.contains('газ')) ids.add('C14.05');
  if (RegExp(r'алкогол|перепил').hasMatch(q)) ids.add('C14.08');
  if (RegExp(
    r'не дышит|без сознания|не просыпается|травм|кровотечен',
  ).hasMatch(q))
    ids.add('C14.01');
  if (RegExp(r'электр|розетк|проводк').hasMatch(q)) ids.add('C04.04');
  if (RegExp(r'затоп|залива|течет вода|течь воды').hasMatch(q))
    ids.add('C03.02');
  if (RegExp(r'угрожа|напали|преследу').hasMatch(q)) ids.add('C17.07');
  if (RegExp(r'пожар|задым|загорел|(?:^| )горит(?: |$)').hasMatch(q))
    ids.add('C14.04');
  // Exact titles remain discoverable after the immediate safety guidance.
  for (final card in cards) {
    if (clean(card.title) == q) ids.add(card.id);
  }
  ids.add('C14.06');
  return [for (final id in ids.toSet()) cards.firstWhere((c) => c.id == id)];
}

List<Skill> get firstFlightJourney => [
  for (final id in [
    'C13.07',
    'C13.08',
    'C13.09',
    'C13.06',
    'C13.10',
    'C13.11',
    'C13.12',
    'C13.13',
    'C13.14',
  ])
    cards.firstWhere((c) => c.id == id),
];

List<Skill> search(String input) {
  final q = clean(input);
  if (q.isEmpty) return cards;
  if (urgent(q)) return [];
  final exact = cards.where((c) => clean(c.title) == q).toList();
  if (exact.isNotEmpty) return exact;
  if ([
    'первый полет',
    'первый перелет',
    'первый раз лечу',
    'лечу первый раз',
    'полет в первый раз',
  ].contains(q))
    return firstFlightJourney;
  if ([
    'общага',
    'общежитие',
    'первое общежитие',
    'первый раз в общаге',
    'жизнь в общежитии',
  ].contains(q)) {
    return cards.where((c) => c.stage == 'Первое общежитие').toList();
  }
  if ([
    'похороны',
    'как организовать похороны',
    'организация похорон',
    'что делать если умер близкий',
    'утрата близкого',
  ].contains(q)) {
    return cards.where((c) => c.stage == 'Утрата близкого').toList();
  }
  final words = q.split(' ');
  bool token(String alias, String word) {
    // Short aliases must match a full word: «риски» is not «рис».
    return alias.length <= 3 || alias.startsWith('рис')
        ? word == alias
        : word.startsWith(alias);
  }

  int score(Skill c) {
    var total = 0;
    for (final raw in c.tags.split('|')) {
      final alias = clean(raw);
      if (alias.isEmpty) continue;
      if (alias.contains(' ')) {
        if (' $q '.contains(' $alias ')) {
          total += 20 + alias.split(' ').length * 7 + alias.length;
        } else if (q.contains(alias)) {
          total += 14 + alias.length;
        }
      } else if (words.any((w) => token(alias, w))) {
        total += (words.contains(alias) ? 8 : 5) + alias.length;
      }
    }
    // Title terms only refine a real alias match, never generate a hit by
    // themselves from common words such as «как» or «что».
    if (total > 0 && clean(c.title) == q) total += 100;
    return total;
  }

  final ranked = [
    for (final c in cards)
      if (score(c) > 0) (card: c, rank: score(c)),
  ];
  ranked.sort((a, b) {
    final cmp = b.rank.compareTo(a.rank);
    return cmp == 0 ? a.card.id.compareTo(b.card.id) : cmp;
  });
  return [for (final r in ranked) r.card];
}

List<Skill> recommendations(int group) => [
  for (final c in cards)
    if (group == 3 || c.audience == 0 || c.audience == group) c,
];

bool guidanceOnly(Skill card) =>
    card.stage == 'Утрата близкого' || card.id == 'C16.18';

List<Skill> learningRecommendations(int group) =>
    recommendations(group).where((card) => !guidanceOnly(card)).toList();

void validate() {
  check(
    cards.isNotEmpty && cards.map((c) => c.id).toSet().length == cards.length,
  );
  for (final c in cards) {
    check(RegExp(r'^C\d\d\.\d\d').hasMatch(c.id));
    check(c.steps.length == 3 && c.items.length >= 2 && c.right != c.wrong);
    check(c.audience >= 0 && c.audience <= 2);
    check(
      [
        c.title,
        c.answer,
        c.why,
        c.mission,
        c.quiz,
        c.explain,
        c.tags,
        c.stage,
        ...c.steps,
        ...c.items,
      ].every((s) => s.trim().isNotEmpty),
    );
    check(c.source.startsWith('https://') || c.source == 'Авторский пример');
  }
}
