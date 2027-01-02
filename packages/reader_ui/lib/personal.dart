part of 'app.dart';

extension Personal on _Life {
  Future<String?> ask(String label, [String old = '']) async {
    var value = old;
    return showDialog<String>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: Text(label),
        content: TextFormField(
          initialValue: old,
          autofocus: true,
          maxLength: 120,
          onChanged: (s) => value = s,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (value.trim().isNotEmpty) Navigator.pop(c, value.trim());
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Future<bool> confirm(String s) async =>
      await showDialog<bool>(
        context: ctx,
        builder: (c) => AlertDialog(
          title: Text(s),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Подтвердить'),
            ),
          ],
        ),
      ) ??
      false;
  List<Widget> lists() => [
    heading('Мои списки'),
    button('Создать свой список', () async {
      final v = await ask('Название списка');
      if (v != null) make(-1, title: v);
    }, primary: true),
    for (int i = 0; i < p.lists.length; i++)
      Card(
        child: ListTile(
          title: Text(p.lists[i]['title']),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => change(() {
            listIndex = i;
            view = 'list';
          }),
        ),
      ),
    heading('Скопировать шаблон', size: 20),
    for (int i = 0; i < cards.length; i++)
      ListTile(
        leading: Icon(symbolFor(i)),
        title: Text(cards[i].stage),
        subtitle: Text(cards[i].title),
        onTap: () => make(i),
      ),
  ];
  List<Widget> personalList() {
    final l = p.lists[listIndex];
    final items = l['items'] as List;
    void move(int i, int offset) => change(() {
      final entry = items.removeAt(i);
      items.insert(i + offset, entry);
    });
    return [
      heading(l['title']),
      body(
        'Готово ${items.where((a) => a['state'] == 1).length} из ${items.where((a) => a['state'] != 2).length}',
      ),
      button('Добавить пункт', () async {
        final v = await ask('Новый пункт');
        if (v != null) change(() => items.add(p.item(v)));
      }, primary: true),
      for (int i = 0; i < items.length; i++)
        Card(
          child: ListTile(
            leading: Checkbox(
              tristate: true,
              value: [false, true, null][items[i]['state']],
              onChanged: (_) =>
                  change(() => items[i]['state'] = (items[i]['state'] + 1) % 3),
            ),
            title: Text(items[i]['title']),
            subtitle: Text(
              ['Нужно', 'Готово', 'Не относится'][items[i]['state']],
            ),
            onTap: () =>
                change(() => items[i]['state'] = (items[i]['state'] + 1) % 3),
            trailing: PopupMenuButton<String>(
              onSelected: (s) async {
                if (s == 'Вверх') move(i, -1);
                if (s == 'Вниз') move(i, 1);
                if (s == 'Изменить') {
                  final v = await ask(s, items[i]['title']);
                  if (v != null) change(() => items[i]['title'] = v);
                }
                if (s == 'Не относится') change(() => items[i]['state'] = 2);
                if (s == 'Удалить') change(() => items.removeAt(i));
              },
              itemBuilder: (_) => [
                for (final s in [
                  'Изменить',
                  'Не относится',
                  if (i > 0) 'Вверх',
                  if (i + 1 < items.length) 'Вниз',
                  'Удалить',
                ])
                  PopupMenuItem(value: s, child: Text(s)),
              ],
            ),
          ),
        ),
      button('Переименовать', () async {
        final v = await ask('Название', l['title']);
        if (v != null) change(() => l['title'] = v);
      }),
      button('Сбросить отметки', () async {
        if (await confirm('Снять все отметки?'))
          change(() {
            for (final i in items) {
              i['state'] = 0;
            }
          });
      }),
      button('Удалить список', () async {
        if (await confirm('Удалить этот список?'))
          change(() {
            p.lists.removeAt(listIndex);
            view = 'lists';
          });
      }),
    ];
  }

  Future<void> guard(Future<void> Function() f) async {
    try {
      await f();
    } catch (_) {
      toast(
        'Операция не выполнена. Проверь разрешения, формат файла и издание.',
      );
    }
  }

  List<Widget> settings() {
    final db = widget.db;
    return [
      heading('Мой прогресс'),
      banner(
        '${p.xp} XP',
        p.xp == 0
            ? 'Первый навык ещё впереди'
            : p.xp == 10
            ? 'Первый навык пройден'
            : 'Пройдено навыков: ${p.xp ~/ 10}',
        Icons.bolt,
      ),
      for (final entry in {
        'retry': 'Повторить',
        'star': 'Избранное',
        'recent': 'Недавно',
      }.entries)
        if (d[entry.key].isNotEmpty)
          ExpansionTile(
            title: Text(entry.value),
            children: [
              for (final id in (d[entry.key] as List).reversed)
                tile(
                  cards.indexWhere((c) => c.id == id),
                  quick: entry.key != 'retry',
                ),
            ],
          ),
      heading('Оформление', size: 20),
      Wrap(
        spacing: 8,
        children: [
          for (int i = 0; i < 3; i++)
            ChoiceChip(
              label: Text(['Система', 'Светлая', 'Тёмная'][i]),
              selected: d['theme'] == i,
              onSelected: (_) => change(() => d['theme'] = i),
            ),
        ],
      ),
      button('Выбрать интересы', () => change(() => d['welcome'] = true)),
      heading('Навык дня', size: 20),
      body(
        'Время доставки зависит от системы. После смены часового пояса выбери время заново.',
      ),
      button(
        'Время напоминания',
        () => guard(() async {
          final t = await showTimePicker(
            context: ctx,
            initialTime: const TimeOfDay(hour: 18, minute: 0),
          );
          if (t == null) return;
          final ok = await reminder.schedule(
            t.hour * 60 + t.minute,
            widget.name,
          );
          if (ok) {
            change(() => d['reminder'] = t.hour * 60 + t.minute);
            toast('Напоминание запланировано');
          } else {
            toast('Нет разрешения на уведомления');
          }
        }),
      ),
      if (d['reminder'] is int)
        body(
          'Выбрано ${(d['reminder'] ~/ 60).toString().padLeft(2, '0')}:${(d['reminder'] % 60).toString().padLeft(2, '0')}',
        ),
      button(
        'Отключить напоминание',
        () => guard(() async {
          await reminder.stop();
          change(() => d.remove('reminder'));
          toast('Отключено');
        }),
      ),
      if (db != null) ...[
        heading('Резервная копия', size: 20),
        body(
          'Удаление приложения может стереть прогресс. Файл содержит личные списки и историю без шифрования. Храни его в надёжном месте. Напоминания настраиваются отдельно.',
        ),
        button(
          'Экспортировать',
          () => guard(() async {
            if (await exportFile(db.edition, db.encode(p)))
              toast('Копия сохранена');
          }),
        ),
        button(
          'Восстановить из файла',
          () => guard(() async {
            final raw = await importFile();
            if (raw == null) return;
            final next = db.decode(raw);
            next.data.remove('reminder');
            if (d['reminder'] != null) next.data['reminder'] = d['reminder'];
            if (!await confirm(
              'Заменить все списки, настройки и прогресс данными из копии?',
            ))
              return;
            await db.write(next);
            if (mounted)
              change(() {
                p = next;
                tab = 0;
                view = '';
              });
          }),
        ),
      ],
      TextButton(
        onPressed: () =>
            showLicensePage(context: ctx, applicationName: widget.name),
        child: const Text('Лицензии'),
      ),
    ];
  }
}
