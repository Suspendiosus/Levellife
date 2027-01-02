part of 'app.dart';

const symbols = [
  Icons.work_outline,
  Icons.checkroom,
  Icons.ramen_dining,
  Icons.key,
  Icons.account_balance_wallet_outlined,
  Icons.folder_open,
  Icons.chat_bubble_outline,
  Icons.event_note,
  Icons.straighten,
  Icons.inventory_2_outlined,
  Icons.flight_takeoff,
  Icons.people_outline,
  Icons.rice_bowl,
];
const visuals = [
  [Icons.water_drop, Icons.battery_charging_full, Icons.shopping_bag],
  [Icons.label, Icons.layers, Icons.inventory_2],
  [Icons.timer, Icons.soup_kitchen, Icons.ramen_dining],
  [Icons.door_front_door, Icons.chair, Icons.notes],
  [Icons.wallet, Icons.remove_circle, Icons.calculate],
  [Icons.mail, Icons.file_copy, Icons.folder],
  [Icons.chat, Icons.table_view, Icons.task],
  [Icons.note, Icons.format_list_numbered, Icons.question_answer],
  [Icons.straighten, Icons.straighten, Icons.straighten],
  [Icons.qr_code, Icons.widgets, Icons.chat],
  [Icons.airplane_ticket, Icons.schedule, Icons.directions_bus],
  [Icons.list, Icons.restaurant, Icons.groups],
  [Icons.grain, Icons.water_drop, Icons.rice_bowl],
];
IconData symbolFor(int i) {
  if (i < symbols.length) return symbols[i];
  final id = cards[i].id.substring(0, 3);
  return switch (id) {
    'C01' => Icons.cleaning_services_outlined,
    'C02' => Icons.build_outlined,
    'C03' => Icons.water_drop_outlined,
    'C04' => Icons.lightbulb_outline,
    'C05' => Icons.home_outlined,
    'C06' => Icons.restaurant,
    'C07' || 'C08' => Icons.account_balance_wallet_outlined,
    'C09' || 'C10' => Icons.work_outline,
    'C11' => Icons.folder_open,
    'C12' => Icons.inventory_2_outlined,
    'C13' => Icons.flight_takeoff,
    'C14' => Icons.event_note,
    'C15' => Icons.wifi,
    'C16' => Icons.people_outline,
    _ => Icons.checklist_rounded,
  };
}

Widget illustration(int i, int j) {
  final label = cards[i].steps[j].split('.').first;
  return Semantics(
    image: true,
    label: label,
    child: ExcludeSemantics(
      child: Container(
        height: 106,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: const Color(0xffcff6e8),
        ),
        child: Center(
          child: i == 8
              ? CustomPaint(size: const Size(210, 95), painter: _Scale(j))
              : i == 0
              ? CustomPaint(size: const Size(210, 100), painter: _Bag(j))
              : ['C02.18', 'C02.20', 'C02.24'].contains(cards[i].id) && j == 1
              ? CustomPaint(size: const Size(230, 100), painter: _Shanks())
              : cards[i].id == 'C02.07' && j == 0
              ? CustomPaint(size: const Size(220, 100), painter: _Profiles())
              : Icon(
                  i < visuals.length
                      ? visuals[i][j]
                      : [
                          'C02.18',
                          'C02.20',
                          'C02.24',
                          'C02.07',
                        ].contains(cards[i].id)
                      ? (j == 2
                            ? Icons.check_circle_outline
                            : Icons.description_outlined)
                      : symbolFor(i),
                  size: 56,
                  color: const Color(0xff22335b),
                ),
        ),
      ),
    ),
  );
}

const ink = Color(0xff172444);

class _Bag extends CustomPainter {
  final int step;
  _Bag(this.step);
  @override
  void paint(Canvas c, Size size) {
    void block(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double radius = 5,
    ]) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      );
      c.drawRRect(r, Paint()..color = color);
      c.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = ink,
      );
    }

    const yellow = Color(0xffffcf58),
        purple = Color(0xff8462ee),
        white = Color(0xfffffbef);
    c.drawOval(
      const Rect.fromLTWH(23, 82, 164, 10),
      Paint()..color = const Color(0xff99dcca),
    );
    if (step == 0) {
      block(46, 17, 14, 9, white);
      block(39, 26, 28, 58, const Color(0xff7bcdf7), 10);
      block(39, 44, 28, 21, white);
      block(80, 18, 7, 66, purple);
      block(79, 15, 18, 19, white);
      block(105, 57, 66, 26, yellow, 10);
      block(109, 32, 60, 25, white, 10);
      block(118, 42, 51, 4, purple);
    }
    if (step == 1) {
      block(44, 12, 45, 72, purple, 9);
      block(49, 19, 35, 50, white);
      block(60, 30, 12, 29, yellow);
      block(55, 38, 22, 10, yellow);
      block(138, 18, 6, 18, white);
      block(155, 18, 6, 18, white);
      block(129, 32, 41, 34, white);
      c.drawPath(
        Path()
          ..moveTo(150, 66)
          ..cubicTo(150, 108, 97, 60, 89, 74),
        Paint()
          ..color = ink
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
      );
    }
    if (step == 2) {
      block(76, 10, 58, 44, purple, 15);
      block(85, 18, 40, 26, const Color(0xffcff6e8), 9);
      block(44, 30, 122, 56, purple, 14);
      block(66, 49, 78, 36, white, 8);
      block(82, 61, 45, 5, yellow);
      block(140, 35, 15, 25, yellow);
    }
  }

  @override
  bool shouldRepaint(_Bag old) => old.step != step;
}

class _Scale extends CustomPainter {
  final int step;
  _Scale(this.step);
  @override
  void paint(Canvas c, Size size) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 38, 202, 50),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xffffda72),
    );
    final pen = Paint()
      ..color = ink
      ..strokeWidth = 1.4;
    for (int n = 0; n <= 50; n++) {
      final x = 15 + 3.6 * n;
      c.drawLine(
        Offset(x, 38),
        Offset(
          x,
          n % 10 == 0
              ? 61
              : n % 5 == 0
              ? 54
              : 47,
        ),
        pen,
      );
      if (n % 10 == 0) {
        final t = TextPainter(
          text: TextSpan(
            text: '${n ~/ 10}',
            style: const TextStyle(color: ink, fontSize: 14),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        t.paint(c, Offset(x - t.width / 2, 62));
      }
    }
    if (step > 0)
      c.drawRect(
        const Rect.fromLTWH(15, 13, 154.8, 22),
        Paint()..color = const Color(0xff5434be),
      );
    if (step == 2)
      c.drawLine(
        const Offset(169.8, 8),
        const Offset(169.8, 56),
        Paint()
          ..color = const Color(0xffbb2825)
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_Scale old) => old.step != step;
}

// Original simplified comparison diagrams: they identify shapes, not a
// manufacturing drawing or an operating instruction.
class _Shanks extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final metal = Paint()..color = const Color(0xffaab7cc);
    void bit(double y, bool slotted) {
      final p = Path()
        ..moveTo(12, y)
        ..lineTo(30, y - 10)
        ..lineTo(109, y - 10)
        ..lineTo(109, y - 7)
        ..lineTo(209, y - 7)
        ..lineTo(209, y + 7)
        ..lineTo(109, y + 7)
        ..lineTo(109, y + 10)
        ..lineTo(30, y + 10)
        ..close();
      c.drawPath(p, metal);
      c.drawPath(p, stroke);
      for (var x = 30.0; x < 103; x += 14) {
        c.drawLine(Offset(x, y + 10), Offset(x + 8, y - 10), stroke);
      }
      if (slotted) {
        for (final dy in [-3.5, 3.5]) {
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(132, y + dy - 2, 47, 4),
              const Radius.circular(2),
            ),
            Paint()..color = ink,
          );
        }
      }
    }

    bit(16, false);
    bit(64, true);
    void label(String text, double y) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: ink,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(c, Offset((size.width - painter.width) / 2, y));
    }

    label('Цилиндрический', 29);
    label('SDS с пазами (условно)', 77);
  }

  @override
  bool shouldRepaint(_Shanks oldDelegate) => false;
}

class _Profiles extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    final fill = Paint()..color = const Color(0xffaab7cc);
    final line = Paint()
      ..color = ink
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final x = 27.0 + i * 55;
      c.drawCircle(Offset(x, 42), 22, fill);
    }
    c.drawLine(const Offset(15, 42), const Offset(39, 42), line);
    for (final x in [82.0, 137.0]) {
      c.drawLine(Offset(x - 12, 42), Offset(x + 12, 42), line);
      c.drawLine(Offset(x, 30), Offset(x, 54), line);
    }
    final fine = Paint()
      ..color = ink
      ..strokeWidth = 2;
    for (final dx in [-1, 1]) {
      for (final dy in [-1, 1]) {
        c.drawLine(
          Offset(137 + dx * 7, 42 + dy * 7),
          Offset(137 + dx * 13, 42 + dy * 13),
          fine,
        );
      }
    }
    final star = Path()
      ..moveTo(192, 27)
      ..lineTo(197, 35)
      ..lineTo(207, 35)
      ..lineTo(202, 42)
      ..lineTo(207, 49)
      ..lineTo(197, 49)
      ..lineTo(192, 57)
      ..lineTo(187, 49)
      ..lineTo(177, 49)
      ..lineTo(182, 42)
      ..lineTo(177, 35)
      ..lineTo(187, 35)
      ..close();
    c.drawPath(star, Paint()..color = ink);
    for (var i = 0; i < 4; i++) {
      final t = TextPainter(
        text: TextSpan(
          text: ['SL', 'PH', 'PZ', 'T'][i],
          style: const TextStyle(
            color: ink,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, Offset(27 + i * 55 - t.width / 2, 70));
    }
  }

  @override
  bool shouldRepaint(_Profiles oldDelegate) => false;
}
