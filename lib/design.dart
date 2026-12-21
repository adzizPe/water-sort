import 'dart:math';
import 'audio.dart';

import 'package:flutter/material.dart';

// Coordinates refer to the original JPEG pixels. Only the requested region
// is visible and hit testing belongs to the enclosing Flutter control.
enum Sheet {
  cover(941, 1672),
  menu(941, 1671),
  play(1024, 1536),
  settings(1214, 1295),
  store(1199, 1312),
  products(1536, 1024);

  const Sheet(this.width, this.height);
  final double width, height;
  String get path => 'assets/design/$name.jpg';
}

class Slice extends StatelessWidget {
  const Slice(this.sheet, this.x, this.y, this.w, this.h,
      {this.radius = 0, super.key});
  final Sheet sheet;
  final double x, y, w, h, radius;
  @override
  Widget build(BuildContext context) => AspectRatio(
      aspectRatio: w / h,
      child: FittedBox(
          child: SizedBox(
              width: w,
              height: h,
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: Stack(children: [
                    Positioned(
                        left: -x,
                        top: -y,
                        width: sheet.width,
                        height: sheet.height,
                        child: Image.asset(sheet.path,
                            excludeFromSemantics: true,
                            filterQuality: FilterQuality.medium))
                  ])))));
}

// The gift spans pixels 838..913 and 1283..1359 of reference 2.
// Trace only the ribbon and parcel, excluding the printed number and halo.
class LevelGift extends StatelessWidget {
  const LevelGift({super.key});
  @override
  Widget build(BuildContext context) => const IgnorePointer(
      child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
            BoxShadow(color: Color(0xbaffbc12), blurRadius: 6, spreadRadius: 1)
          ]),
          child: ClipPath(
              clipper: _GiftOutline(),
              child: Slice(Sheet.menu, 838, 1283, 76, 77))));
}

class _GiftOutline extends CustomClipper<Path> {
  const _GiftOutline();
  @override
  Path getClip(Size size) {
    final p = Path()
      ..moveTo(1, 23)
      ..lineTo(13, 19)
      ..cubicTo(5, 4, 22, -10, 34, 10)
      ..lineTo(39, 11)
      ..cubicTo(52, -7, 65, 3, 62, 19)
      ..lineTo(75, 23)
      ..lineTo(75, 33)
      ..lineTo(72, 36)
      ..lineTo(71, 61)
      ..lineTo(40, 76)
      ..lineTo(6, 62)
      ..lineTo(5, 37)
      ..lineTo(1, 34)
      ..close();
    return p.transform(
        (Matrix4.diagonal3Values(size.width / 76, size.height / 77, 1))
            .storage);
  }

  @override
  bool shouldReclip(_GiftOutline oldClipper) => false;
}

const back = Slice(Sheet.play, 39, 28, 118, 120, radius: 60);
const gearRound = Slice(Sheet.play, 867, 28, 120, 121, radius: 60);
const cross = Slice(Sheet.settings, 1035, 228, 147, 147, radius: 74);
const coin = Slice(Sheet.store, 568, 369, 79, 79, radius: 40);
const playButton = Slice(Sheet.cover, 201, 1354, 542, 156, radius: 78);
const undoButton = Slice(Sheet.play, 84, 1270, 257, 168, radius: 61);
const resetButton = Slice(Sheet.play, 379, 1265, 265, 173, radius: 60);
const hintBulb = Slice(Sheet.play, 770, 1276, 92, 94, radius: 38);
const actions = [
  Slice(Sheet.settings, 94, 681, 332, 186, radius: 48),
  Slice(Sheet.settings, 442, 681, 333, 186, radius: 48),
  Slice(Sheet.settings, 790, 681, 330, 186, radius: 48)
];
const productIcons = [
  Slice(Sheet.products, 97, 31, 150, 150, radius: 75),
  Slice(Sheet.products, 852, 34, 147, 147, radius: 74),
  Slice(Sheet.products, 97, 519, 150, 150, radius: 75),
  Slice(Sheet.products, 860, 510, 154, 154, radius: 77),
];
const navy = Color(0xff071585);
const ocean = [
  Color(0xff56ebff),
  Color(0xff09aafa),
  Color(0xff006bfa),
  Color(0xff113ed6)
];
const leaf = [
  Color(0xffbcff35),
  Color(0xff77f800),
  Color(0xff34d500),
  Color(0xff04a600)
];
const sunset = [
  Color(0xfffff448),
  Color(0xffffbf0a),
  Color(0xffff9f08),
  Color(0xfffc6400)
];

Widget outlined(String text, double size,
        {Color color = Colors.white, Color edge = navy, double stroke = 1.5}) =>
    Text(text,
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: size,
            height: 1.14,
            fontWeight: FontWeight.w900,
            letterSpacing: -.4,
            color: color,
            shadows: [
              Shadow(color: edge, offset: Offset(0, stroke + 1), blurRadius: 1),
              for (int i = 0; i < 12; i++)
                Shadow(
                    color: edge,
                    offset: Offset(cos(i * pi / 6), sin(i * pi / 6)) * stroke)
            ]));

class Shine extends StatelessWidget {
  const Shine(
      {required this.child,
      this.colors = ocean,
      this.radius = 18,
      this.glow = false,
      super.key});
  final Widget child;
  final List<Color> colors;
  final double radius;
  final bool glow;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors),
          border: Border.all(
              width: 1.8,
              color: glow ? const Color(0xfffff4a1) : const Color(0xffaff8ff)),
          boxShadow: [
            if (glow)
              const BoxShadow(
                  color: Colors.amber, blurRadius: 12, spreadRadius: 2),
            const BoxShadow(
                color: navy, spreadRadius: 1.5, offset: Offset(0, 2)),
            const BoxShadow(
                color: Color(0x60000065), offset: Offset(0, 5), blurRadius: 3)
          ]),
      child: Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: CustomPaint(painter: _Gloss(radius))),
            child
          ]));
}

class _Gloss extends CustomPainter {
  const _Gloss(this.r);
  final double r;
  @override
  void paint(Canvas c, Size size) {
    final rect = Offset.zero & size;
    c.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(3), Radius.circular(r - 3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white54,
                Colors.transparent,
                Color(0x49001479)
              ]).createShader(rect));
    final corner = min(r, min(size.width, size.height) / 2);
    c.drawArc(
        Rect.fromLTWH(5, 5, corner * 1.35, corner * 1.35),
        pi * 1.15,
        .72,
        false,
        Paint()
          ..color = Colors.white
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6);
  }

  @override
  bool shouldRepaint(_Gloss oldDelegate) => oldDelegate.r != r;
}

class PictureButton extends StatelessWidget {
  const PictureButton(this.label, this.picture, this.press,
      {this.pad = 0, super.key});
  final String label;
  final Widget picture;
  final VoidCallback? press;
  final double pad;
  @override
  Widget build(BuildContext context) => Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
          label: label,
          button: true,
          enabled: press != null,
          child: Press(
              enabled: press != null,
              child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: press,
                      child: ConstrainedBox(
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                          child: Padding(
                              padding: EdgeInsets.all(pad),
                              child: Opacity(
                                  opacity: press == null ? .63 : 1,
                                  child: picture))))))));
}

// Fade out the two static controls in the JPEG without leaving hard corners.
Widget menuLogo() {
  Widget erase(Widget child, double x) => ShaderMask(
      blendMode: BlendMode.dstOut,
      shaderCallback: (r) => RadialGradient(
          center: Alignment(2 * x / 941 - 1, 2 * 80 / 501 - 1),
          radius: 105 / 501,
          colors: const [Colors.white, Colors.white, Colors.transparent],
          stops: const [0, .82, 1]).createShader(r),
      child: child);
  return feather(erase(erase(const Slice(Sheet.menu, 0, 0, 941, 501), 85), 856),
      sides: .16, top: .14, bottom: .065);
}

class Spray extends CustomPainter {
  const Spray();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 55, size.height / 55);
    for (final (a, length) in [(-.35, 36.0), (.38, 39.0), (1.16, 31.0)]) {
      canvas.save();
      canvas.translate(49, 42);
      canvas.rotate(a);
      final path = Path()
        ..moveTo(0, 0)
        ..cubicTo(-12, -18, -length, -21, -length, -9)
        ..cubicTo(-length, 7, -14, -6, 0, 0);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = navy);
      canvas.drawPath(
          path,
          Paint()
            ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xffb6ffff),
                  Color(0xff02cbff),
                  Color(0xff044ffa)
                ]).createShader(path.getBounds()));
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(-length + 7, -11), width: 7, height: 3),
          Paint()..color = Colors.white);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Spray oldDelegate) => false;
}

Widget feather(Widget child,
    {double sides = .08, double top = .06, double bottom = .06}) {
  Widget mask(Widget w, bool vertical) => ShaderMask(
      shaderCallback: (r) => LinearGradient(
              begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
              end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
              colors: const [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent
              ],
              stops:
                  vertical ? [0, top, 1 - bottom, 1] : [0, sides, 1 - sides, 1])
          .createShader(r),
      blendMode: BlendMode.dstIn,
      child: w);
  return mask(mask(child, true), false);
}

class Press extends StatefulWidget {
  const Press({required this.child, this.enabled = true, super.key});
  final Widget child;
  final bool enabled;
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
      vsync: this,
      lowerBound: -.25,
      value: 0,
      duration: const Duration(milliseconds: 62));
  int? pointer;
  void down(PointerDownEvent e) {
    if (!widget.enabled || pointer != null) return;
    pointer = e.pointer;
    audio.invokeMethod<void>('tap');
    if (!MediaQuery.disableAnimationsOf(context)) controller.forward(from: 0);
  }

  void release(PointerEvent e) async {
    if (e.pointer != pointer) return;
    pointer = null;
    if (controller.value == 0 && !controller.isAnimating) return;
    try {
      if (controller.isAnimating) await controller.forward().orCancel;
      if (mounted && pointer == null) {
        controller.animateBack(0,
            duration: const Duration(milliseconds: 145),
            curve: Curves.easeOutBack);
      }
    } on TickerCanceled {
      return;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
      onPointerDown: down,
      onPointerUp: release,
      onPointerCancel: release,
      child: ScaleTransition(
          scale: Tween<double>(begin: 1, end: .96).animate(controller),
          child: widget.child));
}
