import 'package:material_ui/material_ui.dart';
import 'package:lesson_engine/core.dart';
import 'package:platform_services/services.dart';
part 'personal.dart';
part 'art.dart';

Future<void> launch(String edition, String name, int seed) async {
  WidgetsFlutterBinding.ensureInitialized();
  validate();
  try {
    final db = Store(edition, await getApplicationSupportDirectory());
    runApp(Life(name, seed, db.read(), db: db));
  } catch (_) {
    runApp(Life(name, seed, Profile.fresh(), recovery: true));
  }
}

class Life extends StatefulWidget {
  final String name;
  final int seed;
  final Profile profile;
  final Store? db;
  final bool recovery;
  const Life(
    this.name,
    this.seed,
    this.profile, {
    super.key,
    this.db,
    this.recovery = false,
  });
  @override
  State<Life> createState() => _Life();
}

class _Life extends State<Life> {
  late Profile p = widget.profile;
  JsonRow get d => p.data;
  int tab = 0, index = 0, listIndex = 0;
  String view = '', query = '', category = '';
  bool missed = false;
  final nav = GlobalKey<NavigatorState>();
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final reminder = Reminder();
  BuildContext get ctx => nav.currentState!.overlay!.context;
  void toast(String s) {
    messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s)));
  }

  void change(VoidCallback action) {
    setState(action);
    widget.db?.write(p).catchError((Object _) {
      if (mounted)
        toast('Не удалось сохранить изменения. Проверь свободное место.');
    });
  }

  void go(int i) => setState(() {
    tab = i;
    view = '';
    query = '';
    category = '';
  });
  void open(int i, {bool quick = false}) => change(() {
    index = i;
    view = quick ? 'guide' : 'lesson';
    missed = false;
    p.flag('recent', cards[i].id, true);
    if (!quick) d['focus'] = i;
  });
  void back() => setState(() {
    view = '';
  });
  void make(int i, {String? title}) => change(() {
    p.copyList(i, title: title);
    listIndex = p.lists.length - 1;
    tab = 2;
    view = 'list';
  });
  ThemeData theme(Brightness b) {
    final scheme = ColorScheme.fromSeed(
      seedColor: Color(widget.seed),
      brightness: b,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: b == Brightness.light
          ? const Color(0xfff7f6fb)
          : scheme.surface,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          backgroundColor: b == Brightness.light
              ? Color(widget.seed)
              : scheme.primary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: widget.name,
    debugShowCheckedModeBanner: false,
    navigatorKey: nav,
    scaffoldMessengerKey: messenger,
    locale: const Locale('ru'),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('ru')],
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    themeMode: ThemeMode.values[d['theme']],
    themeAnimationDuration: Duration.zero,
    home: Builder(
      builder: (context) {
        final wide = MediaQuery.sizeOf(context).width >= 720;
        final big = MediaQuery.textScalerOf(context).scale(14) > 20;
        const labels = ['Маршрут', 'Помощь', 'Списки', 'Профиль'];
        const icons = [
          Icons.route_rounded,
          Icons.search_rounded,
          Icons.checklist_rounded,
          Icons.person_outline_rounded,
        ];
        final inner = view.isNotEmpty;
        final showNav = !inner && !d['welcome'];
        final emergency = view == 'sos';
        final page = emergency
            ? sos()
            : view == 'list'
            ? personalList()
            : inner
            ? lesson()
            : d['welcome']
            ? welcome()
            : [home, help, lists, settings][tab]();
        return PopScope(
          canPop: !inner,
          onPopInvokedWithResult: (ok, _) {
            if (!ok) back();
          },
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              leading: inner ? BackButton(onPressed: back) : null,
              centerTitle: false,
              title: Text(
                emergency ? 'Срочно' : widget.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                if (!emergency)
                  TextButton.icon(
                    onPressed: () => setState(() => view = 'sos'),
                    icon: const Icon(Icons.sos_rounded),
                    label: const Text('112'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: showNav && !wide
                ? NavigationBar(
                    selectedIndex: tab,
                    onDestinationSelected: go,
                    labelBehavior: big
                        ? NavigationDestinationLabelBehavior.alwaysHide
                        : NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: [
                      for (int i = 0; i < 4; i++)
                        NavigationDestination(
                          icon: Icon(icons[i]),
                          label: labels[i],
                        ),
                    ],
                  )
                : null,
            body: SafeArea(
              child: Row(
                children: [
                  if (showNav && wide)
                    NavigationRail(
                      selectedIndex: tab,
                      onDestinationSelected: go,
                      labelType: big
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      destinations: [
                        for (int i = 0; i < 4; i++)
                          NavigationRailDestination(
                            icon: Icon(icons[i]),
                            label: Text(labels[i]),
                          ),
                      ],
                    ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 850),
                        child: SingleChildScrollView(
                          key: ValueKey(
                            '$view/$tab/$index/${d['welcome']}/${d['position'][cards[index].id]}',
                          ),
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (widget.recovery && !emergency)
                                const Text(
                                  'Хранилище недоступно. Изменения временные. Исходные данные сохранены.',
                                ),
                              ...page,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  Widget heading(String s, {double size = 26}) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 14),
    child: Text(
      s,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        height: 1.14,
        letterSpacing: -.5,
      ),
    ),
  );
  Widget body(String s) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(s, style: const TextStyle(fontSize: 16, height: 1.4)),
  );
  Widget button(String s, VoidCallback f, {bool primary = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: primary
        ? FilledButton(
            onPressed: f,
            child: Text(s, textAlign: TextAlign.center),
          )
        : OutlinedButton(
            onPressed: f,
            child: Text(s, textAlign: TextAlign.center),
          ),
  );
  Widget box(List<Widget> children, {Color? color}) => Builder(
    builder: (context) => Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
  List<Widget> welcome() => [
    banner(
      'С чего начнём?',
      widget.db?.edition == 'life' || widget.db == null
          ? 'Прокачай навыки, которые в школе не объяснили'
          : 'Практические навыки на каждый день',
      Icons.auto_awesome_rounded,
    ),
    button(
      'Помоги сейчас',
      () => change(() {
        d['welcome'] = false;
        tab = 1;
      }),
    ),
    heading('Что сейчас актуально?', size: 20),
    Wrap(
      spacing: 8,
      children: [
        for (final i in [0, 2, 3, 6, 10])
          ChoiceChip(
            label: Text(cards[i].stage),
            selected: d['focus'] == i,
            onSelected: (_) => change(() => d['focus'] = i),
          ),
      ],
    ),
    heading('Темы рекомендаций', size: 20),
    Wrap(
      spacing: 8,
      children: [
        for (int i = 0; i < 4; i++)
          ChoiceChip(
            label: Text(['Общие', 'Мужские', 'Женские', 'Все'][i]),
            selected: d['group'] == i,
            onSelected: (_) => change(() => d['group'] = i),
          ),
      ],
    ),
    body('Выбор меняет рекомендации. Все материалы открыты при любом выборе.'),
    button(
      'Научи меня',
      () => change(() {
        d['welcome'] = false;
        tab = 0;
      }),
      primary: true,
    ),
    TextButton(
      onPressed: () => change(() {
        d['welcome'] = false;
        tab = 0;
      }),
      child: const Text('Пропустить'),
    ),
  ];
  Widget banner(String title, String subtitle, IconData icon) => box([
    Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xff91efcf),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 34, color: const Color(0xff142340)),
      ),
    ),
    DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white),
      child: heading(title),
    ),
    Text(
      subtitle,
      style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
    ),
  ], color: Color(widget.seed));
  bool has(String key, int i) => d[key].contains(cards[i].id);
  Map<String, List<int>> get routeStages {
    final groups = <String, List<int>>{};
    for (var i = 0; i < cards.length; i++) {
      groups.putIfAbsent(cards[i].stage, () => []).add(i);
    }
    return groups;
  }

  bool mastered(int i) => has('done', i) || has('known', i);

  Widget tile(int i, {bool quick = false}) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: CircleAvatar(
        child: has('done', i) || has('known', i)
            ? const Icon(Icons.check)
            : Icon(symbolFor(i)),
      ),
      title: Text(
        cards[i].title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: quick ? null : Text('${cards[i].stage}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => open(i, quick: quick),
    ),
  );
  List<Widget> home() {
    int i = d['focus'];
    final groups = routeStages;
    final n = groups.values.where((indices) => indices.every(mastered)).length;
    final completed = List.generate(
      cards.length,
      (j) => j,
    ).where(mastered).length;
    return [
      banner(
        cards[i].title,
        '${cards[i].stage}   •   1–3 мин   •   ${p.xp} XP',
        symbolFor(i),
      ),
      button(
        d['position'][cards[i].id] == 1 ? 'Продолжить урок' : 'Начать урок',
        () => open(i),
        primary: true,
      ),
      button('Помоги сейчас', () => go(1)),
      heading('Мой маршрут   $n / ${groups.length}', size: 21),
      body('$completed из ${cards.length} навыков отмечено'),
      LinearProgressIndicator(
        value: completed / cards.length,
        minHeight: 8,
        borderRadius: BorderRadius.circular(8),
      ),
      const SizedBox(height: 16),
      for (final group in groups.entries)
        Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          child: ExpansionTile(
            key: PageStorageKey('stage-${group.key}'),
            initiallyExpanded: group.value.contains(i),
            leading: Icon(symbolFor(group.value.first)),
            title: Text(
              group.key,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${group.value.where(mastered).length} / ${group.value.length} навыков',
            ),
            childrenPadding: const EdgeInsets.symmetric(horizontal: 10),
            children: [for (final j in group.value) tile(j)],
          ),
        ),
      heading('Навык дня', size: 20),
      tile(
        cards.indexOf(
          recommendations(d['group'])[DateTime.now()
                  .difference(DateTime(2025))
                  .inDays %
              recommendations(d['group']).length],
        ),
      ),
    ];
  }

  List<Widget> lesson() {
    final c = cards[index];
    final id = c.id;
    final pos = d['position'][id] ?? 0;
    final quick = view == 'guide';
    void answer(String s) => change(() {
      missed = s != c.right;
      p.flag('retry', id, missed);
      if (!missed) {
        p.complete(id);
        d['position'][id] = 2;
      }
    });
    if (!quick && pos == 1)
      return [
        heading('Проверка'),
        body(c.quiz),
        for (final a in index.isEven ? [c.wrong, c.right] : [c.right, c.wrong])
          button(a, () => answer(a)),
        if (missed || has('retry', index))
          box([heading('Попробуй ещё', size: 20), body(c.explain)]),
        TextButton(
          onPressed: () => change(() => d['position'][id] = 0),
          child: const Text('Вернуться к объяснению'),
        ),
      ];
    if (!quick && pos == 2)
      return [
        banner(
          'Получилось!',
          'Навык освоен   •   Всего ${p.xp} XP',
          Icons.verified_rounded,
        ),
        body(c.explain),
        heading('Если хочешь закрепить', size: 20),
        CheckboxListTile(
          value: has('missions', index),
          onChanged: (v) => change(() => p.flag('missions', id, v!)),
          title: Text(c.mission),
        ),
        button(
          'К маршруту',
          () => change(() {
            final next = List.generate(cards.length, (j) => j).where(
              (j) =>
                  !mastered(j) &&
                  recommendations(d['group']).contains(cards[j]),
            );
            if (next.isNotEmpty) d['focus'] = next.first;
            tab = 0;
            view = '';
          }),
          primary: true,
        ),
        button('Повторить урок', () => change(() => d['position'][id] = 0)),
        button('Создать чек-лист', () => make(index)),
      ];
    return [
      Text(
        '${c.stage.toUpperCase()}   /   ${quick ? 'ПАМЯТКА' : 'УРОК'}',
        style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
      ),
      heading(c.title),
      body(c.answer),
      if (c.caution.isNotEmpty)
        box([
          Text(c.caution, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      if (index == 2 || index == 12)
        box([
          const Text(
            'Осторожно, кипяток и пар. Если не знаешь, как выключить плиту, сначала разберись с её инструкцией. Не начинай готовить на неисправной плите.',
          ),
        ]),
      if (!quick) body(c.why),
      for (int j = 0; j < 3; j++)
        box([
          illustration(index, j),
          heading('Шаг ${j + 1}', size: 18),
          body(c.steps[j]),
        ]),
      if (quick) body(c.why),
      if (!quick)
        button(
          'Проверить себя',
          () => change(() => d['position'][id] = 1),
          primary: true,
        ),
      button('Создать чек-лист', () => make(index)),
      button(
        has('star', index) ? 'Убрать из избранного' : 'В избранное',
        () => change(() => p.flag('star', id, !has('star', index))),
      ),
      if (!quick)
        button(
          has('known', index) ? 'Вернуть в обучение' : 'Уже умею',
          () => change(() => p.flag('known', id, !has('known', index))),
        ),
      body('Понадобится · ${c.items.join(', ')}'),
      SelectableText(
        '${c.id} · RU · v1 · Учебная версия\n${c.source}\n02.01.2027 · Без экспертной вычитки',
      ),
    ];
  }

  static const categoryLabels = {
    'C01': 'Дом и быт',
    'C02': 'Инструменты',
    'C03': 'Сантехника',
    'C04': 'Электрика',
    'C05': 'Жильё и ЖКХ',
    'C06': 'Кухня',
    'C07': 'Деньги',
    'C08': 'Налоги',
    'C09': 'Работа',
    'C10': 'Трудовые права',
    'C11': 'Документы',
    'C12': 'Покупки',
    'C13': 'Транспорт',
    'C14': 'Здоровье',
    'C15': 'Цифровой быт',
    'C16': 'Общение',
    'C17': 'Право',
  };

  Iterable<Skill> get guideResults => search(query).where(
    (c) =>
        query.trim().isNotEmpty ||
        category.isEmpty ||
        c.id.startsWith(category),
  );

  List<Widget> help() => [
    heading('Помоги сейчас'),
    TextFormField(
      initialValue: query,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Как сварить рис?',
        border: OutlineInputBorder(),
      ),
      onChanged: (s) => setState(() => query = s),
    ),
    const SizedBox(height: 16),
    if (urgent(query))
      ...sos()
    else if (guideResults.isEmpty)
      body('Проверенного ответа пока нет. Попробуй другое слово.')
    else ...[
      if (query.isEmpty) ...[
        heading('Первый раз', size: 20),
        Wrap(
          spacing: 8,
          children: [
            for (final i in [3, 4, 10, 7, 8, 6])
              ActionChip(
                label: Text(cards[i].stage),
                onPressed: () => open(i, quick: true),
              ),
          ],
        ),
        heading('Разделы', size: 20),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('Все'),
              selected: category.isEmpty,
              onSelected: (_) => setState(() => category = ''),
            ),
            for (final entry in categoryLabels.entries)
              if (cards.any((c) => c.id.startsWith(entry.key)))
                ChoiceChip(
                  label: Text(entry.value),
                  selected: category == entry.key,
                  onSelected: (_) => setState(() => category = entry.key),
                ),
          ],
        ),
        heading('Быстрые инструкции', size: 20),
      ],
      for (final c in guideResults) tile(cards.indexOf(c), quick: true),
    ],
  ];
  List<Widget> sos() => [
    heading('Что делать, если всё пошло не так'),
    box([
      heading('Россия · 112'),
      body(
        'При непосредственной опасности позвони 112 из безопасного места. Сообщи, что случилось, где ты находишься и есть ли пострадавшие. Следуй указаниям диспетчера.',
      ),
      const SelectableText(
        '112',
        style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold),
      ),
    ]),
    body(
      'Набери номер самостоятельно. Приложение не вызывает помощь. В другой стране используй местный экстренный номер.',
    ),
    const SelectableText(
      'МЧС России · 02.01.2027\nhttps://mchs.gov.ru/deyatelnost/bezopasnost-grazhdan/kak-pravilno-vyzvat-skoruyu_5',
    ),
  ];
}
