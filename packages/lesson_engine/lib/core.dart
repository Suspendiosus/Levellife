import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
part 'catalog.dart';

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
bool urgent(String q) => RegExp(
  r'пожар|горит|загорел|запах газа|пахнет газ|угрожа|травм|задым|залива|затоп|112|напали|утечка газа',
).hasMatch(clean(q));
List<Skill> search(String input) {
  final q = clean(input);
  if (q.isEmpty) return cards;
  if (urgent(q)) return [];
  final words = q.split(' ');
  return cards
      .where(
        (c) => c.tags
            .split('|')
            .any(
              (s) => s.contains(' ')
                  ? q.contains(s)
                  : words.any(
                      (w) => s.startsWith('рис') ? w == s : w.startsWith(s),
                    ),
            ),
      )
      .toList();
}

void validate() {
  check(
    cards.length == 13 && cards.map((c) => c.id).toSet().length == cards.length,
  );
  for (final c in cards) {
    check(RegExp(r'^C\d\d\.\d\d').hasMatch(c.id));
    check(c.steps.length == 3 && c.items.length >= 2 && c.right != c.wrong);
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
