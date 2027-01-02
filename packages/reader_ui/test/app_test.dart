import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_engine/core.dart';
import 'package:reader_ui/app.dart';

void main() {
  testWidgets('home offers clear routes and separates skills from help', (
    t,
  ) async {
    final p = Profile.fresh()..data['welcome'] = false;
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    expect(find.text('Научи меня'), findsOneWidget);
    expect(find.text('Помоги сейчас'), findsOneWidget);
    await t.tap(find.text('Научи меня'));
    await t.pumpAndSettle();
    expect(find.text('Мой маршрут'), findsOneWidget);
    final stage = find.text('Первый перелёт');
    await t.ensureVisible(stage.first);
    await t.tap(stage.first);
    await t.pumpAndSettle();
    expect(find.text(cards[10].title), findsOneWidget);
    await t.tap(find.text(cards[10].title));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text(cards[10].title), findsOneWidget);
  });
  testWidgets('dormitory search opens a packing list and saves a checklist', (
    t,
  ) async {
    final p = Profile.fresh()..data['welcome'] = false;
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    await t.tap(find.text('Помощь'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'что взять в общагу');
    await t.pumpAndSettle();
    final title = find.text('Что взять с собой в общежитие?').first;
    await t.ensureVisible(title);
    await t.tap(title);
    await t.pumpAndSettle();
    final button = find.text('Создать чек-лист');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(p.lists.last['guide'], 'C05.24');
    expect(
      (p.lists.last['items'] as List).any((i) => i['title'] == 'Тапочки'),
      isTrue,
    );
  });
  testWidgets('bereavement is a sober guide, never a quiz', (t) async {
    final p = Profile.fresh()..data['welcome'] = false;
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    await t.tap(find.text('Помощь'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'как организовать похороны');
    await t.pumpAndSettle();
    await t.tap(find.text('Что делать, если умер близкий человек дома?'));
    await t.pumpAndSettle();
    expect(
      find.textContaining('Надеемся, что сия чаша минует вас'),
      findsOneWidget,
    );
    expect(find.text('Проверить себя'), findsNothing);
    expect(p.xp, 0);
  });
  testWidgets('personal lists are one tap from the personal hub', (t) async {
    final p = Profile.fresh()..data['welcome'] = false;
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    await t.tap(find.text('Моё'));
    await t.pumpAndSettle();
    await t.tap(find.text('Мои чек-листы'));
    await t.pumpAndSettle();
    expect(find.text('Создать свой список'), findsOneWidget);
  });
  testWidgets('search retains query after opening a guide and can be cleared', (
    t,
  ) async {
    final p = Profile.fresh()..data['welcome'] = false;
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    await t.tap(find.text('Помощь'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'паспортный контроль');
    await t.pumpAndSettle();
    await t.tap(find.text('Как пройти паспортный контроль и таможню?'));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('паспортный контроль'), findsOneWidget);
    await t.tap(find.byTooltip('Очистить поиск'));
    await t.pumpAndSettle();
    expect(find.text('Разделы'), findsOneWidget);
    expect(find.text('паспортный контроль'), findsNothing);
  });
  testWidgets('urgent oil search preserves SOS and offers relevant guidance', (
    t,
  ) async {
    final p = Profile.fresh()..data['welcome'] = false;
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    await t.tap(find.text('Помощь'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'горит масло');
    await t.pumpAndSettle();
    expect(find.text('Россия · 112'), findsOneWidget);
    expect(
      find.text('Что делать, если загорелось масло на сковороде?'),
      findsOneWidget,
    );
  });
  testWidgets('learn, retry, search and make a copy', (t) async {
    await t.pumpWidget(
      Life('База жизни: туториал', 0xff5534ca, Profile.fresh()),
    );
    Future<void> tap(String s) async {
      final f = find.text(s).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Пропустить');
    await tap('Начать урок');
    await tap('Проверить себя');
    await tap(cards.first.wrong);
    expect(find.text(cards.first.explain), findsOneWidget);
    await tap(cards.first.right);
    await tap('К маршруту');
    await tap('Помощь');
    await t.enterText(find.byType(TextField), 'макарошки');
    await t.pumpAndSettle();
    await tap(cards[2].title);
    await tap('Создать чек-лист');
    expect(find.text('Щипцы'), findsOneWidget);
  });
  testWidgets('expanded catalog opens a new lesson with all steps and a list', (
    t,
  ) async {
    await t.pumpWidget(
      Life('База жизни: туториал', 0xff5534ca, Profile.fresh()),
    );
    Future<void> tap(String s) async {
      final f = find.text(s).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Пропустить');
    await tap('Помощь');
    await t.enterText(find.byType(TextField), 'перфоратор');
    await t.pumpAndSettle();
    final skill = cards.firstWhere((c) => c.id == 'C02.18');
    await tap(skill.title);
    expect(find.text(skill.answer), findsOneWidget);
    expect(t.takeException(), isNull);
    await tap('Создать чек-лист');
    expect(find.text(skill.items.first), findsOneWidget);
  });
  testWidgets('library category does not hide results from other categories', (
    t,
  ) async {
    await t.pumpWidget(
      Life('База жизни: туториал', 0xff5534ca, Profile.fresh()),
    );
    Future<void> tap(String s) async {
      final f = find.text(s).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Пропустить');
    await tap('Помощь');
    await tap('Инструменты');
    expect(find.text('Чем дрель отличается от перфоратора?'), findsOneWidget);
    expect(find.text('Как сварить макароны?'), findsNothing);
    await t.enterText(find.byType(TextField), 'макароны');
    await t.pumpAndSettle();
    expect(find.text('Как сварить макароны?'), findsOneWidget);
  });
  testWidgets('personalized onboarding keeps opposite topics searchable', (
    t,
  ) async {
    final p = Profile.fresh();
    await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
    Future<void> tap(String s) async {
      final f = find.text(s).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Женские');
    await tap('Научи меня');
    expect(p.data['group'], 2);
    await tap('Помощь');
    await t.enterText(find.byType(TextField), 'уролог');
    await t.pumpAndSettle();
    expect(
      find.text('Как подготовиться к первому визиту к урологу?'),
      findsOneWidget,
    );
  });
  for (final size in [
    const Size(320, 640),
    const Size(390, 844),
    const Size(768, 1024),
    const Size(1180, 820),
  ]) {
    testWidgets('adaptive $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      t.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final p = Profile.fresh();
      p.data['welcome'] = false;
      p.data['theme'] = 2;
      await t.pumpWidget(Life('База жизни: туториал', 0xff5534ca, p));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
