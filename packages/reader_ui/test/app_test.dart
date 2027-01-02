import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_engine/core.dart';
import 'package:reader_ui/app.dart';

void main() {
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
