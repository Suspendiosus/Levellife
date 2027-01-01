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
              : Icon(visuals[i][j], size: 56, color: const Color(0xff22335b)),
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
