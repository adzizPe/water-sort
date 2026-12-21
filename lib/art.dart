import 'dart:math';
import 'package:flutter/material.dart';
import 'game.dart';
import 'design.dart';

const ink = Color(0xff10117c);

class Wave extends StatelessWidget {
  const Wave({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
      height: min(MediaQuery.sizeOf(context).width * .212, 108),
      child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.white, Colors.white],
              stops: [0, .44, 1]).createShader(r),
          child: const FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                  width: 941,
                  height: 210,
                  child: Slice(Sheet.menu, 0, 1461, 941, 210)))));
}

class Sky extends CustomPainter {
  const Sky(this.tubes);
  final bool tubes;
  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final w = size.width, h = size.height;
    final r = Random(7);
    for (final a in [
      (.16, .17, -.38),
      (.82, .16, .36),
      (.02, .45, .55),
      (.97, .54, -.42),
      (.12, .85, -.38),
      (.96, .8, .38)
    ]) {
      if (!tubes) break;
      c.save();
      c.translate(w * a.$1, h * a.$2);
      c.rotate(a.$3);
      final body = RRect.fromRectAndCorners(
          const Rect.fromLTWH(-13, -25, 26, 53),
          bottomLeft: const Radius.circular(13),
          bottomRight: const Radius.circular(13));
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withOpacity(.135);
      c.drawRRect(body, line);
      c.drawRRect(
          RRect.fromRectAndRadius(
              const Rect.fromLTWH(-16, -31, 32, 7), const Radius.circular(4)),
          line);
      c.clipRRect(body);
      for (int k = 0; k < 3; k++) {
        c.drawRect(
            Rect.fromLTWH(-13, -17 + k * 15, 26, 15),
            Paint()
              ..color = Colors.lightBlueAccent.withOpacity(.09 + k * .045));
      }
      c.drawLine(const Offset(-8, -23), const Offset(-8, 18), line);
      c.restore();
    }
    for (int i = 0; i < 39; i++) {
      final p = Offset(w * r.nextDouble(), h * r.nextDouble());
      final d = 2 + r.nextDouble() * 6;
      final tint = i % 3 == 0 ? Colors.cyanAccent : Colors.white;
      if (i % 6 == 0) {
        c.drawCircle(
            p,
            d * 1.85,
            Paint()
              ..shader = RadialGradient(
                      colors: [Colors.transparent, tint.withOpacity(.22)])
                  .createShader(Rect.fromCircle(center: p, radius: d * 2)));
        c.drawArc(
            Rect.fromCircle(center: p, radius: d * 1.46),
            3.55,
            .75,
            false,
            Paint()
              ..strokeCap = StrokeCap.round
              ..style = PaintingStyle.stroke
              ..color = Colors.white38
              ..strokeWidth = 2);
      } else {
        c.save();
        c.translate(p.dx, p.dy);
        c.drawPath(
            Path()
              ..moveTo(0, -d)
              ..quadraticBezierTo(1, -1, d, 0)
              ..quadraticBezierTo(1, 1, 0, d)
              ..quadraticBezierTo(-1, 1, -d, 0)
              ..quadraticBezierTo(-1, -1, 0, -d),
            Paint()..color = tint.withOpacity(.1 + r.nextDouble() * .48));
        c.restore();
      }
    }
  }

  @override
  bool shouldRepaint(Sky oldDelegate) => oldDelegate.tubes != tubes;
}

class GameButton extends StatelessWidget {
  const GameButton(this.label, this.icon, this.action,
      {super.key, this.lime = false});
  final String label;
  final IconData icon;
  final VoidCallback action;
  final bool lime;
  @override
  Widget build(BuildContext context) => Press(
      child: Shine(
          colors: lime ? leaf : ocean,
          radius: 26,
          child: Material(
              color: Colors.transparent,
              child: InkWell(
                  onTap: action,
                  borderRadius: BorderRadius.circular(26),
                  child: SizedBox(
                      height: 51,
                      width: double.infinity,
                      child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(children: [
                                Icon(icon,
                                    color: Colors.white,
                                    size: 28,
                                    shadows: const [
                                      Shadow(color: navy, offset: Offset(0, 2))
                                    ]),
                                const SizedBox(width: 6),
                                outlined(label, 21,
                                    edge: lime ? const Color(0xff10650c) : navy)
                              ]))))))));
}

typedef Move = ({int from, int to, int count});

class Layout {
  final int count;
  Layout(this.count, this.level);
  final int level;
  bool get flask => level > 10;
  int get columns => flask
      ? 3
      : count <= 5
          ? count
          : (count + 1) ~/ 2;
  double get scale => flask ? .85 : min(count > 5 ? .9 : 1.0, 3.5 / columns);
  double get height => flask
      ? (count <= 6 ? 380 : 494)
      : count <= 5
          ? 380
          : 494;
  double get hitWidth => 350 / columns;
  Offset point(int i) {
    final row = i ~/ columns;
    if (flask) {
      final n = min(columns, count - row * columns);
      return Offset((i % columns + .5) * 360 / n,
          71 + row * (count <= 6 ? 165.0 : 145.0));
    }
    final n = row == 0 ? columns : count - columns;
    return Offset(
        (i % columns + .5) * 360 / n, count <= 5 ? 118 : 82 + row * 205);
  }
}

enum Bottle { classic, round, star }

class GlassPainter extends CustomPainter {
  GlassPainter(this.board, this.selected, this.move, this.pour, this.raising,
      this.destination,
      {required this.background, required this.level})
      : super(
            repaint: background
                ? null
                : move == null
                    ? raising
                    : pour);
  final bool background;
  final int level;
  Bottle shape(int index) => level <= 10
      ? Bottle.classic
      : level <= 20
          ? Bottle.round
          : level <= 25 || index.isEven
              ? Bottle.star
              : Bottle.round;

  final Board board;
  final int? selected, destination;
  final Move? move;
  final Animation<double> pour, raising;
  double get t => pour.value;
  double get raise => Curves.easeOut.transform(raising.value);
  static const colors = [
    Color(0xff009cff),
    Color(0xffff3b99),
    Color(0xffffe50b),
    Color(0xff19ed19),
    Color(0xffc638ff),
    Color(0xffff8503),
    Color(0xfff52628)
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final grid = Layout(board.length, level);
    final s = grid.scale;
    final m = move;
    final flow = Curves.easeInOut.transform(((t - .3) / .45).clamp(0, 1));
    final lift =
        Curves.easeInOut.transform(min(t / .3, (1 - t) / .25).clamp(0, 1));
    for (int i = 0; i < board.length; i++) {
      if (i == m?.from) continue;
      final chosen = i == selected;
      if (background == (chosen || i == m?.to)) continue;
      final p = grid.point(i);
      c.save();
      c.translate(p.dx, p.dy - (chosen ? raise * 20 : 0));
      c.scale(s);
      tube(c, shape(i), board[i], chosen || destination == i,
          add: i == m?.to ? flow * m!.count : 0,
          incoming: m == null ? null : board[m.from].last);
      c.restore();
    }
    if (background || m == null) return;
    final from = grid.point(m.from), to = grid.point(m.to);
    final dir = to.dx < 180 ? -1.0 : 1.0;
    final lip = Offset.lerp(
        from - const Offset(0, 20),
        to + Offset(dir * (level <= 10 ? 5 : -6), -min(80 * s, to.dy - 34)),
        lift)!;
    final remaining = board[m.from].length - flow * m.count;
    final classic = level <= 10;
    final h = max(.05, remaining * 51);
    final slope = h >= 87 ? (174 - h) / 30 : 174 * 174 / (120 * h);
    final angle =
        dir * lift * (classic ? atan(slope) : atan2(118 - remaining * 30, 18));
    if (flow > 0 && flow < 1) {
      final start = lip +
          Offset(dir * (classic ? 28 : 18) * cos(angle),
                  (classic ? 28 : 18) * sin(angle).abs()) *
              s;
      final end = to +
          Offset(
              start.dx - to.dx,
              s *
                  (classic
                      ? (174 - 51 * (board[m.to].length + flow * m.count))
                      : bottleSurface(board[m.to].length + flow * m.count, 0)));
      c.drawLine(
          start,
          end,
          Paint()
            ..strokeCap = StrokeCap.round
            ..color = colors[board[m.from].last.index]
            ..strokeWidth = 7 * s);
    }
    c.save();
    c.translate(lip.dx, lip.dy);
    c.scale(s);
    c.rotate(angle);
    tube(c, shape(m.from), board[m.from], false,
        remove: flow * m.count, angle: angle);
    c.restore();
  }

  static final flasks = {
    Bottle.round: Path()
      ..moveTo(-18, 0)
      ..lineTo(-18, 16)
      ..cubicTo(-82, 42, -56, 126, 0, 126)
      ..cubicTo(56, 126, 82, 42, 18, 16)
      ..lineTo(18, 0)
      ..close(),
    Bottle.star: Path()
      ..moveTo(-18, 0)
      ..lineTo(-18, 14)
      ..quadraticBezierTo(-18, 29, -31, 32)
      ..lineTo(-52, 37)
      ..quadraticBezierTo(-66, 40, -56, 53)
      ..lineTo(-38, 73)
      ..quadraticBezierTo(-34, 77, -36, 86)
      ..lineTo(-42, 112)
      ..quadraticBezierTo(-44, 128, -30, 121)
      ..lineTo(-6, 109)
      ..quadraticBezierTo(0, 106, 6, 109)
      ..lineTo(30, 121)
      ..quadraticBezierTo(44, 128, 42, 112)
      ..lineTo(36, 86)
      ..quadraticBezierTo(34, 77, 38, 73)
      ..lineTo(56, 53)
      ..quadraticBezierTo(66, 40, 52, 37)
      ..lineTo(31, 32)
      ..quadraticBezierTo(18, 29, 18, 14)
      ..lineTo(18, 0)
      ..close()
  };
  double bottleSurface(double units, double angle) {
    final a = angle.abs();
    return (126 - 34 * units) * cos(a) + (56 - 32 * units) * sin(a);
  }

  void drawBottle(Canvas c, Bottle kind, List<Water> layers, bool active,
      double angle, double add, double remove, Water? incoming) {
    final path = flasks[kind]!;
    const bounds = Rect.fromLTRB(-61, 0, 61, 126);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..color = active ? Colors.yellow : Colors.white;
    c.drawPath(path, Paint()..color = const Color(0x88271c88));
    c.save();
    c.clipPath(path);
    c.save();
    c.rotate(-angle);
    // Keep the top colour in contact with the rim during a pour.
    final left = layers.length - remove;
    final tilt = angle.abs();
    final fraction =
        tilt == 0 ? 0.0 : (tilt / atan2(118 - left * 30, 18)).clamp(0.0, 1.0);
    final correction = (18 * sin(tilt) - bottleSurface(left, angle)) * fraction;
    double units = 0;
    void layer(Water water, double n) {
      if (n <= 0) return;
      final lower =
          units == 0 ? 160.0 : bottleSurface(units, angle) + correction;
      units += n;
      final top = bottleSurface(units, angle) + correction;
      c.drawRect(Rect.fromLTRB(-160, top, 160, lower + .5),
          Paint()..color = colors[water.index]);
      c.drawRect(Rect.fromLTRB(-160, top, 160, top + 2),
          Paint()..color = Colors.white30);
    }

    for (int i = 0; i < layers.length; i++) {
      layer(layers[i], (layers.length - remove - i).clamp(0, 1));
    }
    if (add > 0) layer(incoming!, add);
    c.restore();
    c.drawRect(
        bounds,
        Paint()
          ..shader = const LinearGradient(colors: [
            Colors.white54,
            Colors.white10,
            Colors.transparent,
            Color(0x44080065),
            Colors.white38
          ], stops: [
            0,
            .21,
            .46,
            .86,
            1
          ]).createShader(bounds));
    c.drawOval(
        const Rect.fromLTWH(-34, 40, 13, 20), Paint()..color = Colors.white38);
    c.restore();
    c.drawPath(path, edge);
    final rim = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -6, 48, 12), const Radius.circular(6));
    c.drawRRect(rim, Paint()..color = const Color(0xff574bce));
    c.drawRRect(rim, edge);
  }

  // Invert the projected area of a tilted rectangular column so layers stay level.
  double surface(double depth, double angle) {
    final a = 174 * cos(angle), b = 60 * sin(angle).abs();
    final f = (depth / 174).clamp(0, 1);
    final q = min(f, 1 - f);
    final delta = q * max(a, b) < min(a, b) / 2
        ? sqrt(2 * a * b * q)
        : q * max(a, b) + min(a, b) / 2;
    return (f < .5 ? a + b - delta : delta) - b / 2;
  }

  static final _waterPaints = [
    for (final color in colors)
      Paint()
        ..shader = LinearGradient(colors: [
          Color.lerp(color, ink, .42)!,
          color,
          color,
          Color.lerp(color, ink, .3)!
        ]).createShader(const Rect.fromLTWH(-30, 0, 60, 174))
  ];

  void tube(Canvas c, Bottle kind, List<Water> layers, bool active,
      {double angle = 0, double add = 0, double remove = 0, Water? incoming}) {
    if (kind != Bottle.classic) {
      drawBottle(c, kind, layers, active, angle, add, remove, incoming);
      return;
    }
    const rect = Rect.fromLTWH(-30, 0, 60, 174);
    final glass = RRect.fromRectAndCorners(rect,
        bottomLeft: const Radius.circular(30),
        bottomRight: const Radius.circular(30));
    if (active) {
      c.drawRRect(
          glass,
          Paint()
            ..color = Colors.amber
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    } else {
      c.drawRRect(glass.shift(const Offset(0, 3)),
          Paint()..color = const Color(0x66071585));
    }
    c.save();
    c.clipRRect(glass);
    c.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff1e26bc),
                Color(0xff4931c9),
                Color(0xff6222d2)
              ]).createShader(rect));
    double depth = 0;
    c.save();
    c.rotate(-angle);
    void layer(Water water, double units) {
      if (units <= 0) return;
      final bottom = surface(depth, angle);
      depth += units * 51;
      final area = Rect.fromLTRB(-190, surface(depth, angle), 190, bottom + .4);
      c.drawRect(area, _waterPaints[water.index]);
    }

    for (int i = 0; i < layers.length; i++) {
      layer(layers[i], (layers.length - remove - i).clamp(0, 1));
    }
    if (add > 0) layer(incoming!, add);
    c.restore();
    final bottom = 174 - depth;
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-24, 7, 8, 148), const Radius.circular(4)),
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white38, Colors.white24, Colors.transparent])
              .createShader(rect));
    if (angle == 0 && bottom < 174) {
      c.drawOval(
          Rect.fromCenter(center: Offset(0, bottom), width: 60, height: 5),
          Paint()..color = Colors.white38);
    }
    c.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(colors: [
            Colors.white10,
            Colors.white38,
            Colors.transparent,
            Colors.transparent,
            Colors.white24
          ], stops: [
            0,
            .11,
            .22,
            .85,
            1
          ]).createShader(rect));
    c.restore();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = active ? Colors.yellow : Colors.white;
    c.drawRRect(glass, edge);
    final rim = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-34, -5, 68, 11), const Radius.circular(6));
    c.drawRRect(rim, Paint()..color = const Color(0xff5947ca));
    c.drawRRect(rim, edge);
    c.drawLine(
        const Offset(-26, -1),
        const Offset(-14, -1),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2
          ..color = Colors.white70);
  }

  @override
  bool shouldRepaint(GlassPainter oldDelegate) =>
      level != oldDelegate.level ||
      background != oldDelegate.background ||
      board != oldDelegate.board ||
      selected != oldDelegate.selected ||
      destination != oldDelegate.destination ||
      move != oldDelegate.move;
}

// One finite burst anchored to the rim, repainted without rebuilding the board.
class TubeBurst extends CustomPainter {
  TubeBurst(this.origin, this.scale, this.time) : super(repaint: time);
  final Offset origin;
  final double scale;
  final Animation<double> time;
  static const palette = [
    Colors.amberAccent,
    Colors.pinkAccent,
    Colors.cyanAccent,
    Colors.limeAccent,
    Colors.white,
    Colors.orangeAccent
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final random = Random(413);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    final paint = Paint()
      ..color = Colors.yellowAccent.withOpacity(.9 * sin(pi * t))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawRRect(
        RRect.fromRectAndCorners(const Rect.fromLTWH(-31, 0, 62, 175),
            bottomLeft: const Radius.circular(31),
            bottomRight: const Radius.circular(31)),
        paint);
    final paper = Paint();
    for (int i = 0; i < 30; i++) {
      final u = ((t - random.nextDouble() * .12) / .88).clamp(0.0, 1.0);
      final angle = (random.nextDouble() - .5) * 2.5;
      final speed = 110 + random.nextDouble() * 130;
      final x = sin(angle) * speed * u * .58;
      final y = 180 * u * u - cos(angle) * speed * u;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i + u * 11);
      canvas.scale(.35 + .65 * cos(u * 10 + i).abs(), 1);
      paper.color =
          palette[i % palette.length].withOpacity(min(1.0, (1 - u) * 3));
      if (u > 0) canvas.drawRect(const Rect.fromLTWH(-2.2, -4, 4.4, 8), paper);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TubeBurst oldDelegate) =>
      origin != oldDelegate.origin ||
      scale != oldDelegate.scale ||
      time != oldDelegate.time;
}
